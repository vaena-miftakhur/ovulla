import {
  BadRequestException,
  ConflictException,
  InternalServerErrorException,
  Injectable,
  NotFoundException,
  UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { InjectRepository } from '@nestjs/typeorm';
import * as bcrypt from 'bcrypt';
import { createHash, randomBytes, timingSafeEqual } from 'node:crypto';
import { OAuth2Client, type TokenPayload } from 'google-auth-library';
import { IsNull, Repository } from 'typeorm';
import { UsersService } from '../users/users.service.js';
import { ForgotPasswordDto } from './dto/forgot-password.dto.js';
import { LoginDto } from './dto/login.dto.js';
import { PasswordRecoveryDto } from './dto/password-recovery.dto.js';
import { RegisterDto } from './dto/register.dto.js';
import { VerifyPasswordDto } from './dto/verify-password.dto.js';
import { RefreshToken } from './entities/refresh-token.entity.js';

interface ResetTokenEntry {
  tokenHash: string;
  expiresAt: Date;
}

// Masa berlaku refresh token: 7 hari (dalam milidetik)
const REFRESH_TOKEN_TTL_MS = 7 * 24 * 60 * 60 * 1000;
const MINIMUM_AGE_YEARS = 17;

/**
 * AuthService menangani seluruh alur autentikasi:
 * - Registrasi akun publik (tanpa hak memilih role admin) + age-gating 17+
 * - Login dengan verifikasi password bcrypt & penerbitan JWT + Refresh Token
 * - Rotasi Refresh Token (`refresh`) & pencabutan sesi (`logout`)
 * - Lupa password (`forgotPassword`), pemulihan password (`passwordRecovery`), dan verifikasi password
 */
@Injectable()
export class AuthService {
  // Penyimpanan sementara token reset password di memori (untuk produksi gunakan database/Redis)
  private readonly resetTokens = new Map<string, ResetTokenEntry>();
  private readonly googleAuthClient = new OAuth2Client();

  constructor(
    private readonly usersService: UsersService,
    private readonly jwtService: JwtService,
    private readonly configService: ConfigService,
    @InjectRepository(RefreshToken)
    private readonly refreshTokenRepository: Repository<RefreshToken>,
  ) {}

  /**
   * Mendaftarkan pengguna baru melalui endpoint publik.
   * Keamanan: user publik TIDAK diperbolehkan menentukan role admin sendiri.
   * Password otomatis di-hash di dalam UsersService.create().
   */
  async register(registerDto: RegisterDto): Promise<{
    id: string;
    nama: string;
    email: string;
  }> {
    const birthDate = (registerDto as RegisterDto & { dateOfBirth?: string | Date })
      .dateOfBirth;
    if (birthDate !== undefined) {
      this.assertMinimumAge(birthDate, MINIMUM_AGE_YEARS);
    }

    const user = await this.usersService.create({
      nama: registerDto.nama,
      email: registerDto.email,
      password: registerDto.password,
    });

    return {
      id: user.id,
      nama: user.nama,
      email: user.email,
    };
  }

  async loginWithGoogle(
    idToken: string,
    dateOfBirth?: string | Date,
  ): Promise<{
    access_token: string;
    token_type: string;
    expires_in: number;
    refresh_token: string;
  }> {
    const payload = await this.verifyGoogleIdToken(idToken);
    const email = payload.email;

    let user = await this.usersService.findByGoogleSub(payload.sub);
    if (!user) {
      if (dateOfBirth !== undefined) {
        this.assertMinimumAge(dateOfBirth, MINIMUM_AGE_YEARS);
      }

      const emailUser = await this.usersService.findByEmail(email);
      if (emailUser) {
        throw new ConflictException(
          'Email sudah terdaftar. Login dengan password lalu hubungkan akun Google.',
        );
      }

      user = await this.usersService.createGoogleUser(
        (payload.name ?? email.split('@')[0]).slice(0, 100),
        email,
        payload.sub,
      );
    }

    if (!user.isActive) {
      throw new UnauthorizedException('Akun tidak aktif');
    }

    return this.issueTokens(user.id);
  }

  async linkGoogleAccount(userId: string, idToken: string): Promise<{
    message: string;
  }> {
    const payload = await this.verifyGoogleIdToken(idToken);
    const user = await this.usersService.findById(userId);
    if (user.email.toLowerCase() !== payload.email!.trim().toLowerCase()) {
      throw new UnauthorizedException(
        'Email Google harus sama dengan email akun yang sedang login',
      );
    }

    await this.usersService.linkGoogleAccount(userId, payload.sub);
    return { message: 'Akun Google berhasil dihubungkan' };
  }

  private async verifyGoogleIdToken(
    idToken: string,
  ): Promise<TokenPayload & { email: string }> {
    const audiences = this.configService
      .get<string>('GOOGLE_CLIENT_IDS')
      ?.split(',')
      .map((clientId) => clientId.trim())
      .filter(Boolean);

    if (!audiences?.length) {
      throw new InternalServerErrorException(
        'Google login belum dikonfigurasi di backend',
      );
    }

    let payload: TokenPayload | undefined;
    try {
      const ticket = await this.googleAuthClient.verifyIdToken({
        idToken,
        audience: audiences,
      });
      payload = ticket.getPayload();
    } catch {
      throw new UnauthorizedException('Google ID token tidak valid');
    }

    const email = payload?.email?.trim().toLowerCase();
    if (
      !payload ||
      !email ||
      payload?.email_verified !== true ||
      !email.endsWith('@gmail.com')
    ) {
      throw new UnauthorizedException(
        'Akun Google harus memiliki alamat Gmail terverifikasi',
      );
    }

    return { ...payload, email };
  }

  async login(loginDto: LoginDto): Promise<{
    access_token: string;
    token_type: string;
    expires_in: number;
    refresh_token: string;
  }> {
    const user = await this.usersService.findByEmailWithPassword(
      loginDto.email,
    );

    if (!user || !user.isActive || !user.password) {
      throw new UnauthorizedException('Email atau password tidak valid');
    }

    const isValid = await bcrypt.compare(loginDto.password, user.password);
    if (!isValid) {
      throw new UnauthorizedException('Email atau password tidak valid');
    }

    return this.issueTokens(user.id);
  }

  async refresh(refreshToken: string): Promise<{
    access_token: string;
    token_type: string;
    expires_in: number;
    refresh_token: string;
  }> {
    const tokenHash = this.hashToken(refreshToken);

    const storedToken = await this.refreshTokenRepository.findOne({
      where: { tokenHash, revokedAt: IsNull() },
    });

    if (!storedToken || storedToken.expiresAt.getTime() < Date.now()) {
      throw new UnauthorizedException(
        'Refresh token tidak valid atau sudah kedaluwarsa',
      );
    }

    const user = await this.usersService.findById(storedToken.userId);
    if (!user.isActive) {
      throw new UnauthorizedException('Akun tidak aktif');
    }

    storedToken.revokedAt = new Date();
    await this.refreshTokenRepository.save(storedToken);

    return this.issueTokens(user.id);
  }

  async logout(refreshToken: string): Promise<{ message: string }> {
    const tokenHash = this.hashToken(refreshToken);
    const storedToken = await this.refreshTokenRepository.findOne({
      where: { tokenHash, revokedAt: IsNull() },
    });

    if (storedToken) {
      storedToken.revokedAt = new Date();
      await this.refreshTokenRepository.save(storedToken);
    }

    return { message: 'Logout berhasil' };
  }

  async forgotPassword(forgotPasswordDto: ForgotPasswordDto): Promise<{
    message: string;
    resetToken: string;
    expiresAt: Date;
  }> {
    const user = await this.usersService.findByEmail(forgotPasswordDto.email);

    if (!user) {
      throw new NotFoundException(
        `User dengan email ${forgotPasswordDto.email} tidak ditemukan`,
      );
    }

    const resetToken = randomBytes(32).toString('hex');
    const expiresAt = new Date(Date.now() + 15 * 60 * 1000);

    this.resetTokens.set(user.email, {
      tokenHash: this.hashToken(resetToken),
      expiresAt,
    });

    return {
      message: 'Token reset password berhasil dibuat',
      resetToken,
      expiresAt,
    };
  }

  async passwordRecovery(
    passwordRecoveryDto: PasswordRecoveryDto,
  ): Promise<{ message: string }> {
    const tokenEntry = this.resetTokens.get(passwordRecoveryDto.email);
    if (!tokenEntry || tokenEntry.expiresAt.getTime() < Date.now()) {
      this.resetTokens.delete(passwordRecoveryDto.email);
      throw new BadRequestException(
        'Token reset password tidak valid atau sudah kedaluwarsa',
      );
    }

    const incomingHash = Buffer.from(
      this.hashToken(passwordRecoveryDto.resetToken),
      'hex',
    );
    const storedHash = Buffer.from(tokenEntry.tokenHash, 'hex');

    if (
      incomingHash.length !== storedHash.length ||
      !timingSafeEqual(incomingHash, storedHash)
    ) {
      throw new BadRequestException(
        'Token reset password tidak valid atau sudah kedaluwarsa',
      );
    }

    const user = await this.usersService.findByEmail(passwordRecoveryDto.email);
    if (!user) {
      throw new NotFoundException(
        `User dengan email ${passwordRecoveryDto.email} tidak ditemukan`,
      );
    }

    await this.usersService.updatePassword(
      user.id,
      passwordRecoveryDto.newPassword,
    );

    this.resetTokens.delete(passwordRecoveryDto.email);

    return {
      message: 'Password berhasil diubah',
    };
  }

  async verifyPassword(verifyPasswordDto: VerifyPasswordDto): Promise<{
    message: string;
    isValid: boolean;
  }> {
    const user = await this.usersService.findByEmailWithPassword(
      verifyPasswordDto.email,
    );

    if (!user) {
      throw new NotFoundException(
        `User dengan email ${verifyPasswordDto.email} tidak ditemukan`,
      );
    }

    const isValid = user.password
      ? await bcrypt.compare(verifyPasswordDto.password, user.password)
      : false;

    return {
      message: isValid ? 'Password sesuai' : 'Password tidak sesuai',
      isValid,
    };
  }

  private assertMinimumAge(birthDateInput: string | Date, minAge: number): void {
    const birthDate = new Date(birthDateInput);
    if (Number.isNaN(birthDate.getTime())) {
      throw new BadRequestException('Tanggal lahir tidak valid');
    }

    const now = new Date();
    let age = now.getUTCFullYear() - birthDate.getUTCFullYear();
    const monthDiff = now.getUTCMonth() - birthDate.getUTCMonth();
    if (
      monthDiff < 0 ||
      (monthDiff === 0 && now.getUTCDate() < birthDate.getUTCDate())
    ) {
      age--;
    }

    if (age < minAge) {
      throw new BadRequestException(
        `Minimal usia pendaftaran adalah ${minAge} tahun`,
      );
    }
  }

  private async issueTokens(userId: string): Promise<{
    access_token: string;
    token_type: string;
    expires_in: number;
    refresh_token: string;
  }> {
    const payload = { sub: userId };
    const accessToken = await this.jwtService.signAsync(payload);

    const rawRefreshToken = randomBytes(48).toString('hex');
    const tokenEntity = this.refreshTokenRepository.create({
      userId,
      tokenHash: this.hashToken(rawRefreshToken),
      expiresAt: new Date(Date.now() + REFRESH_TOKEN_TTL_MS),
      revokedAt: null,
    });
    await this.refreshTokenRepository.save(tokenEntity);

    const expiresInSeconds = this.parseExpiresInSeconds(
      this.configService.get<string>('JWT_EXPIRES_IN') ?? '15m',
    );

    return {
      access_token: accessToken,
      token_type: 'Bearer',
      expires_in: expiresInSeconds,
      refresh_token: rawRefreshToken,
    };
  }

  private hashToken(token: string): string {
    return createHash('sha256').update(token).digest('hex');
  }

  private parseExpiresInSeconds(value: string): number {
    const match = /^(\d+)([smhd]?)$/.exec(value.trim());
    if (!match) {
      return 900;
    }
    const amount = Number(match[1]);
    switch (match[2]) {
      case 's':
        return amount;
      case 'm':
        return amount * 60;
      case 'h':
        return amount * 3600;
      case 'd':
        return amount * 86400;
      default:
        return amount;
    }
  }
}
