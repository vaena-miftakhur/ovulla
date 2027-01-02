import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

class OnnxPrediction {
  final int label;
  final List<double> probabilities;
  final double rawScore;

  const OnnxPrediction({
    required this.label,
    required this.probabilities,
    this.rawScore = 0,
  });

  double get confidence =>
      probabilities.isEmpty ? 0 : probabilities.reduce(math.max);
}

class _ProtoField {
  final int number;
  final int wireType;
  final int varint;
  final Uint8List bytes;

  const _ProtoField({
    required this.number,
    required this.wireType,
    this.varint = 0,
    required this.bytes,
  });
}

class _OnnxProtoReader {
  static final Uint8List _empty = Uint8List(0);

  static (int, int) _readVarint(Uint8List data, int pos) {
    int result = 0;
    int shift = 0;
    while (pos < data.length) {
      final b = data[pos++];
      result |= (b & 0x7f) << shift;
      if ((b & 0x80) == 0) return (result, pos);
      shift += 7;
    }
    return (result, pos);
  }

  static List<_ProtoField> parseFields(Uint8List data) {
    final fields = <_ProtoField>[];
    int pos = 0;
    while (pos < data.length) {
      final (tag, nextPos) = _readVarint(data, pos);
      pos = nextPos;
      final fieldNum = tag >> 3;
      final wireType = tag & 0x07;
      if (wireType == 0) {
        final (v, p) = _readVarint(data, pos);
        pos = p;
        fields.add(
          _ProtoField(number: fieldNum, wireType: wireType, varint: v, bytes: _empty),
        );
      } else if (wireType == 2) {
        final (len, p) = _readVarint(data, pos);
        pos = p;
        final end = math.min(pos + len, data.length);
        fields.add(
          _ProtoField(
            number: fieldNum,
            wireType: wireType,
            bytes: Uint8List.sublistView(data, pos, end),
          ),
        );
        pos = end;
      } else if (wireType == 5) {
        final end = math.min(pos + 4, data.length);
        fields.add(
          _ProtoField(
            number: fieldNum,
            wireType: wireType,
            bytes: Uint8List.sublistView(data, pos, end),
          ),
        );
        pos = end;
      } else if (wireType == 1) {
        final end = math.min(pos + 8, data.length);
        fields.add(
          _ProtoField(
            number: fieldNum,
            wireType: wireType,
            bytes: Uint8List.sublistView(data, pos, end),
          ),
        );
        pos = end;
      } else {
        break;
      }
    }
    return fields;
  }

  static double _bytesToFloat32(Uint8List b) {
    final bd = ByteData.sublistView(b);
    return bd.getFloat32(0, Endian.little);
  }

  static Map<String, dynamic> extractNodeAttributes(
    Uint8List modelBytes,
    String targetOpType,
  ) {
    final top = parseFields(modelBytes);
    for (final f in top) {
      if (f.number != 7 || f.wireType != 2) continue; // graph
      final graphFields = parseFields(f.bytes);
      for (final gf in graphFields) {
        if (gf.number != 1 || gf.wireType != 2) continue; // node
        final nodeFields = parseFields(gf.bytes);
        String opType = '';
        for (final nf in nodeFields) {
          if (nf.number == 4 && nf.wireType == 2) {
            opType = utf8.decode(nf.bytes, allowMalformed: true);
            break;
          }
        }
        if (opType != targetOpType) continue;

        final attrs = <String, dynamic>{};
        for (final nf in nodeFields) {
          if (nf.number != 5 || nf.wireType != 2) continue; // attribute
          final attrFields = parseFields(nf.bytes);
          String name = '';
          int attrType = 0;
          for (final af in attrFields) {
            if (af.number == 1 && af.wireType == 2) {
              name = utf8.decode(af.bytes, allowMalformed: true);
            } else if (af.number == 20 && af.wireType == 0) {
              attrType = af.varint;
            }
          }
          if (name.isEmpty) continue;

          switch (attrType) {
            case 6: // FLOATS
              final floats = <double>[];
              for (final af in attrFields) {
                if (af.number == 7 && af.wireType == 5) {
                  floats.add(_bytesToFloat32(af.bytes));
                } else if (af.number == 7 && af.wireType == 2) {
                  final bd = ByteData.sublistView(af.bytes);
                  for (int i = 0; i + 4 <= bd.lengthInBytes; i += 4) {
                    floats.add(bd.getFloat32(i, Endian.little));
                  }
                }
              }
              attrs[name] = floats;
              break;
            case 7: // INTS
              final ints = <int>[];
              for (final af in attrFields) {
                if (af.number == 8 && af.wireType == 0) {
                  ints.add(af.varint);
                } else if (af.number == 8 && af.wireType == 2) {
                  int p = 0;
                  while (p < af.bytes.length) {
                    final (v, np) = _readVarint(af.bytes, p);
                    p = np;
                    ints.add(v);
                  }
                }
              }
              attrs[name] = ints;
              break;
            case 8: // STRINGS
              final strs = <String>[];
              for (final af in attrFields) {
                if (af.number == 9 && af.wireType == 2) {
                  strs.add(utf8.decode(af.bytes, allowMalformed: true));
                }
              }
              attrs[name] = strs;
              break;
            case 3: // STRING
              for (final af in attrFields) {
                if (af.number == 4 && af.wireType == 2) {
                  attrs[name] = utf8.decode(af.bytes, allowMalformed: true);
                }
              }
              break;
            default:
              break;
          }
        }
        return attrs;
      }
    }
    throw FormatException('ONNX operator "$targetOpType" tidak ditemukan.');
  }
}

/// Eksekutor pure-Dart untuk node `SVMClassifier` (linear kernel) dari `.onnx`.
class OnnxLinearSvmModel {
  final List<int> classLabels;
  final List<double> coefficients;
  final List<double> supportVectors;
  final List<int> vectorsPerClass;
  final double rho;
  final int featureCount;

  const OnnxLinearSvmModel({
    required this.classLabels,
    required this.coefficients,
    required this.supportVectors,
    required this.vectorsPerClass,
    required this.rho,
    required this.featureCount,
  });

  factory OnnxLinearSvmModel.fromBytes(Uint8List bytes) {
    final attrs = _OnnxProtoReader.extractNodeAttributes(bytes, 'SVMClassifier');
    final labels = (attrs['classlabels_ints'] as List<int>?) ?? const [0, 1];
    final coeffs = (attrs['coefficients'] as List<double>?) ?? const [];
    final sv = (attrs['support_vectors'] as List<double>?) ?? const [];
    final vpc = (attrs['vectors_per_class'] as List<int>?) ?? const [];
    final rhoList = (attrs['rho'] as List<double>?) ?? const [0.0];
    final svCount = coeffs.length;
    final featureCount = svCount > 0 ? sv.length ~/ svCount : 0;

    return OnnxLinearSvmModel(
      classLabels: labels,
      coefficients: coeffs,
      supportVectors: sv,
      vectorsPerClass: vpc,
      rho: rhoList.isNotEmpty ? rhoList.first : 0.0,
      featureCount: featureCount,
    );
  }

  OnnxPrediction predict(List<double> input) {
    if (input.length != featureCount) {
      throw ArgumentError(
        'Jumlah fitur SVM tidak sesuai: diterima ${input.length}, dibutuhkan $featureCount.',
      );
    }

    double sum = rho;
    final svCount = coefficients.length;
    for (int i = 0; i < svCount; i++) {
      final offset = i * featureCount;
      double dot = 0;
      for (int f = 0; f < featureCount; f++) {
        dot += supportVectors[offset + f] * input[f];
      }
      sum += coefficients[i] * dot;
    }

    // Sesuai spesifikasi ONNX ai.onnx.ml.SVMClassifier binary:
    // koefisien kelas pertama (+) dan kelas kedua (-), sehingga sum > 0 => classLabels[0].
    final predictedLabel = sum > 0
        ? (classLabels.isNotEmpty ? classLabels[0] : 0)
        : (classLabels.length > 1 ? classLabels[1] : 1);

    final probClass0 = 1.0 / (1.0 + math.exp(-sum));
    final probClass1 = 1.0 - probClass0;

    return OnnxPrediction(
      label: predictedLabel,
      probabilities: [probClass0, probClass1],
      rawScore: sum,
    );
  }
}

class _TreeLeaf {
  final int classId;
  final double weight;
  const _TreeLeaf(this.classId, this.weight);
}

class _TreeNode {
  final bool isLeaf;
  final int featureId;
  final double threshold;
  final int trueNodeId;
  final int falseNodeId;
  final List<_TreeLeaf> leaves;

  const _TreeNode({
    required this.isLeaf,
    required this.featureId,
    required this.threshold,
    required this.trueNodeId,
    required this.falseNodeId,
    this.leaves = const [],
  });
}

/// Eksekutor pure-Dart untuk node `TreeEnsembleClassifier` dari `.onnx`.
class OnnxTreeEnsembleModel {
  final List<int> classLabels;
  final List<Map<int, _TreeNode>> _trees;
  final int maxFeatureIndex;
  final bool _singleClassBinary;

  int get treeCount => _trees.length;

  const OnnxTreeEnsembleModel._({
    required this.classLabels,
    required this._trees,
    required this.maxFeatureIndex,
    required this._singleClassBinary,
  });

  factory OnnxTreeEnsembleModel.fromBytes(Uint8List bytes) {
    final attrs = _OnnxProtoReader.extractNodeAttributes(
      bytes,
      'TreeEnsembleClassifier',
    );
    final labels = (attrs['classlabels_int64s'] as List<int>?) ?? const [0, 1];
    final nodeTreeIds = (attrs['nodes_treeids'] as List<int>?) ?? const [];
    final nodeIds = (attrs['nodes_nodeids'] as List<int>?) ?? const [];
    final featureIds = (attrs['nodes_featureids'] as List<int>?) ?? const [];
    final values = (attrs['nodes_values'] as List<double>?) ?? const [];
    final modes = (attrs['nodes_modes'] as List<String>?) ?? const [];
    final trueIds = (attrs['nodes_truenodeids'] as List<int>?) ?? const [];
    final falseIds = (attrs['nodes_falsenodeids'] as List<int>?) ?? const [];

    final classTreeIds = (attrs['class_treeids'] as List<int>?) ?? const [];
    final classNodeIds = (attrs['class_nodeids'] as List<int>?) ?? const [];
    final classIds = (attrs['class_ids'] as List<int>?) ?? const [];
    final classWeights = (attrs['class_weights'] as List<double>?) ?? const [];

    final leafLookup = <String, List<_TreeLeaf>>{};
    for (int i = 0; i < classTreeIds.length; i++) {
      final key = '${classTreeIds[i]}:${classNodeIds[i]}';
      leafLookup.putIfAbsent(key, () => []).add(
        _TreeLeaf(classIds[i], classWeights[i]),
      );
    }

    int maxTreeId = -1;
    for (final t in nodeTreeIds) {
      if (t > maxTreeId) maxTreeId = t;
    }

    final trees = List<Map<int, _TreeNode>>.generate(
      maxTreeId + 1,
      (_) => <int, _TreeNode>{},
    );

    int maxFeat = 0;
    for (int i = 0; i < nodeIds.length; i++) {
      final tid = nodeTreeIds[i];
      final nid = nodeIds[i];
      final isLeaf = modes[i] == 'LEAF';
      final fid = featureIds[i];
      if (!isLeaf && fid > maxFeat) maxFeat = fid;
      trees[tid][nid] = _TreeNode(
        isLeaf: isLeaf,
        featureId: fid,
        threshold: values[i],
        trueNodeId: trueIds[i],
        falseNodeId: falseIds[i],
        leaves: isLeaf ? (leafLookup['$tid:$nid'] ?? const []) : const [],
      );
    }

    final uniqueClassIds = classIds.toSet();
    final isSingleClassBinary =
        labels.length == 2 && uniqueClassIds.length == 1 && uniqueClassIds.contains(0);

    return OnnxTreeEnsembleModel._(
      classLabels: labels,
      trees: trees,
      maxFeatureIndex: maxFeat,
      singleClassBinary: isSingleClassBinary,
    );
  }

  OnnxPrediction predict(List<double> input) {
    if (input.length <= maxFeatureIndex) {
      throw ArgumentError(
        'Jumlah fitur RF tidak sesuai: diterima ${input.length}, minimal ${maxFeatureIndex + 1}.',
      );
    }

    final scores = List<double>.filled(classLabels.length, 0.0);
    for (final tree in _trees) {
      var node = tree[0];
      while (node != null && !node.isLeaf) {
        final nextId = input[node.featureId] <= node.threshold
            ? node.trueNodeId
            : node.falseNodeId;
        node = tree[nextId];
      }
      if (node != null) {
        for (final leaf in node.leaves) {
          if (leaf.classId >= 0 && leaf.classId < scores.length) {
            scores[leaf.classId] += leaf.weight;
          }
        }
      }
    }

    final List<double> probs;
    if (_singleClassBinary) {
      // skl2onnx menyimpan bobot kelas 0 saja (p1 = 1 - p0) untuk RF biner.
      final p0 = scores[0].clamp(0.0, 1.0);
      final p1 = (1.0 - p0).clamp(0.0, 1.0);
      probs = [p0, p1];
    } else {
      final total = scores.fold<double>(0.0, (a, b) => a + b);
      probs = total > 0
          ? scores.map((s) => s / total).toList()
          : List<double>.filled(scores.length, 0.0);
    }

    int bestIdx = 0;
    for (int i = 1; i < probs.length; i++) {
      if (probs[i] > probs[bestIdx]) bestIdx = i;
    }

    return OnnxPrediction(
      label: classLabels[bestIdx],
      probabilities: probs,
      rawScore: probs[bestIdx],
    );
  }
}
