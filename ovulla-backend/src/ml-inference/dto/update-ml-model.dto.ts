import { PartialType, PickType } from '@nestjs/mapped-types';
import { UploadMlModelDto } from './upload-ml-model.dto.js';

export class UpdateMlModelDto extends PartialType(
  PickType(UploadMlModelDto, [
    'display_name',
    'version',
    'feature_keys',
    'scaler_mean',
    'scaler_scale',
  ] as const),
) {}
