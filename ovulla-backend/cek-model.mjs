import fs from 'node:fs';
import ort from 'onnxruntime-node';

for (const folder of ['pcos', 'sperma']) {
  for (const file of fs.readdirSync(`models/${folder}`)) {
    if (!file.endsWith('.onnx')) continue;
    const model = await ort.InferenceSession.create(`models/${folder}/${file}`);
    console.log(`\n${folder}/${file}`);
    console.log('input :', model.inputNames, model.inputMetadata);
    console.log('output:', model.outputNames);
  }
}