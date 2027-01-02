import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
  Res,
  UploadedFile,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { memoryStorage } from 'multer';
import type { Response } from 'express';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { Public } from '../common/decorators/public.decorator.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { UpdateMlModelDto } from './dto/update-ml-model.dto.js';
import { UploadMlModelDto } from './dto/upload-ml-model.dto.js';
import type { MlModelKey } from './entities/ml-inference.entity.js';
import { MlInferenceService } from './ml-inference.service.js';

const MAX_ONNX_BYTES = 100 * 1024 * 1024; // 100 MB

@Controller('ml-inference')
export class MlInferenceController {
  constructor(private readonly mlService: MlInferenceService) {}

  @UseGuards(JwtAuthGuard, PermissionsGuard)
  @RequirePermissions('ml_models.manage')
  @Get()
  findAll(@Query('model_key') modelKey?: MlModelKey) {
    return this.mlService.findAll(modelKey);
  }

  @Public()
  @Get('active')
  findActive(@Query('model_key') modelKey?: MlModelKey) {
    return this.mlService.findActive(modelKey);
  }

  @UseGuards(JwtAuthGuard, PermissionsGuard)
  @RequirePermissions('ml_models.manage')
  @Patch(':id/deactivate')
  deactivate(@Param('id', ParseUUIDPipe) id: string) {
    return this.mlService.deactivate(id);
  }


  @Public()
  @Get(':key/file')
  async downloadActiveFile(
    @Param('key') key: MlModelKey,
    @Res() res: Response,
  ) {
    const { model, filePath } = await this.mlService.getActiveFile(key);
    res.setHeader('X-Model-Version', model.version);
    if (model.sha256) {
      res.setHeader('X-Model-Sha256', model.sha256);
    }
    return res.download(filePath, model.file_name);
  }

  @UseGuards(JwtAuthGuard, PermissionsGuard)
  @RequirePermissions('ml_models.manage')
  @Post('upload')
  @UseInterceptors(
    FileInterceptor('file', {
      storage: memoryStorage(),
      limits: { fileSize: MAX_ONNX_BYTES },
    }),
  )
  upload(
    @UploadedFile() file: Express.Multer.File,
    @Body() dto: UploadMlModelDto,
  ) {
    return this.mlService.uploadModel(file, dto);
  }

  @UseGuards(JwtAuthGuard, PermissionsGuard)
  @RequirePermissions('ml_models.manage')
  @Patch(':id')
  update(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: UpdateMlModelDto,
  ) {
    return this.mlService.updateMetadata(id, dto);
  }

  @UseGuards(JwtAuthGuard, PermissionsGuard)
  @RequirePermissions('ml_models.manage')
  @Patch(':id/activate')
  activate(@Param('id', ParseUUIDPipe) id: string) {
    return this.mlService.activate(id);
  }

  @UseGuards(JwtAuthGuard, PermissionsGuard)
  @RequirePermissions('ml_models.manage')
  @Delete(':id')
  remove(@Param('id', ParseUUIDPipe) id: string) {
    return this.mlService.remove(id);
  }
}
