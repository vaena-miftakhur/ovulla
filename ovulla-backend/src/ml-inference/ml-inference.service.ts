import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import * as crypto from 'node:crypto';
import * as fs from 'node:fs/promises';
import * as path from 'node:path';
import { DataSource, Repository } from 'typeorm';
import { UpdateMlModelDto } from './dto/update-ml-model.dto.js';
import { UploadMlModelDto } from './dto/upload-ml-model.dto.js';
import {
  MlInferenceModel,
  type MlModelKey,
} from './entities/ml-inference.entity.js';

@Injectable()
export class MlInferenceService {
  private readonly modelsRoot = path.resolve(process.cwd(), 'models');

  constructor(
    @InjectRepository(MlInferenceModel)
    private readonly modelRepo: Repository<MlInferenceModel>,
    private readonly dataSource: DataSource,
  ) {}

  private resolveSafeModelPath(storagePath: string): string {
    const resolved = path.resolve(storagePath);
    const rootWithSep = this.modelsRoot.endsWith(path.sep)
      ? this.modelsRoot
      : `${this.modelsRoot}${path.sep}`;

    if (resolved !== this.modelsRoot && !resolved.startsWith(rootWithSep)) {
      throw new BadRequestException('Path model di luar direktori models/');
    }
    return resolved;
  }

  async uploadModel(
    file: Express.Multer.File,
    dto: UploadMlModelDto,
  ): Promise<MlInferenceModel> {
    if (!file) {
      throw new BadRequestException('File .onnx wajib diunggah');
    }

    const originalExt = path.extname(file.originalname).toLowerCase();
    if (originalExt !== '.onnx') {
      throw new BadRequestException('Hanya file dengan ekstensi .onnx yang diizinkan');
    }

    const version = (dto.version || `v${Date.now()}`).trim();
    const safeBase = path
      .basename(file.originalname, originalExt)
      .replace(/[^a-zA-Z0-9_-]/g, '_');
    const fileName = `${version}_${safeBase}.onnx`;

    const targetDir = path.resolve(this.modelsRoot, dto.model_key);
    await fs.mkdir(targetDir, { recursive: true });

    const targetPath = path.join(targetDir, fileName);
    const sha256 = crypto
      .createHash('sha256')
      .update(file.buffer)
      .digest('hex');

    await fs.writeFile(targetPath, file.buffer);

    return this.dataSource.transaction(async (manager) => {
      const txRepo = manager.getRepository(MlInferenceModel);

      if (dto.activate_now) {
        await txRepo.update({ model_key: dto.model_key }, { is_active: false });
      }

      const record = txRepo.create({
        model_key: dto.model_key,
        display_name: dto.display_name.trim(),
        version,
        file_name: fileName,
        storage_path: targetPath,
        sha256,
        feature_keys: dto.feature_keys ?? null,
        scaler_mean: dto.scaler_mean ?? null,
        scaler_scale: dto.scaler_scale ?? null,
        is_active: Boolean(dto.activate_now),
        file_size_bytes: file.size,
      });

      return txRepo.save(record);
    });
  }

  async findAll(modelKey?: MlModelKey): Promise<MlInferenceModel[]> {
    return this.modelRepo.find({
      where: modelKey ? { model_key: modelKey } : {},
      order: { model_key: 'ASC', is_active: 'DESC', created_at: 'DESC' },
    });
  }

  async findActive(modelKey?: MlModelKey): Promise<MlInferenceModel[]> {
    return this.modelRepo.find({
      where: modelKey
        ? { model_key: modelKey, is_active: true }
        : { is_active: true },
      order: { model_key: 'ASC' },
    });
  }

  async findOne(id: string): Promise<MlInferenceModel> {
    const model = await this.modelRepo.findOne({ where: { id } });
    if (!model) {
      throw new NotFoundException(`Model ML dengan id ${id} tidak ditemukan`);
    }
    return model;
  }

  async updateMetadata(
    id: string,
    dto: UpdateMlModelDto,
  ): Promise<MlInferenceModel> {
    const model = await this.findOne(id);
    if (dto.display_name !== undefined) {
      model.display_name = dto.display_name.trim();
    }
    if (dto.version !== undefined) {
      model.version = dto.version.trim();
    }
    if (dto.feature_keys !== undefined) {
      model.feature_keys = dto.feature_keys;
    }
    if (dto.scaler_mean !== undefined) {
      model.scaler_mean = dto.scaler_mean;
    }
    if (dto.scaler_scale !== undefined) {
      model.scaler_scale = dto.scaler_scale;
    }
    return this.modelRepo.save(model);
  }

  async activate(id: string): Promise<MlInferenceModel> {
    const target = await this.findOne(id);

    return this.dataSource.transaction(async (manager) => {
      const txRepo = manager.getRepository(MlInferenceModel);
      await txRepo.update({ model_key: target.model_key }, { is_active: false });
      target.is_active = true;
      return txRepo.save(target);
    });
  }

   async deactivate(id: string) {
    const model = await this.modelRepo.findOne({ where: { id } });
    if (!model) {
      throw new NotFoundException('Model ML tidak ditemukan');
    }
    model.is_active = false;
    return this.modelRepo.save(model);
  }


  async getActiveFile(modelKey: MlModelKey): Promise<{
    model: MlInferenceModel;
    filePath: string;
  }> {
    const model = await this.modelRepo.findOne({
      where: { model_key: modelKey, is_active: true },
      order: { updated_at: 'DESC' },
    });

    if (!model) {
      throw new NotFoundException(
        `Tidak ada model aktif untuk key "${modelKey}"`,
      );
    }

    const filePath = this.resolveSafeModelPath(model.storage_path);
    await fs.access(filePath);
    return { model, filePath };
  }

  async remove(id: string): Promise<{ deleted: boolean; id: string }> {
    const model = await this.findOne(id);
    if (model.is_active) {
      throw new ConflictException(
        'Model yang sedang aktif tidak bisa dicopot. Aktifkan versi lain terlebih dahulu.',
      );
    }

    const safePath = this.resolveSafeModelPath(model.storage_path);
    await this.modelRepo.remove(model);
    await fs.unlink(safePath).catch(() => undefined);

    return { deleted: true, id };
  }
}
