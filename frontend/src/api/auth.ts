import api from './client';
import type { AuthRequest, AuthResponse } from '../types';

export async function login(credentials: AuthRequest): Promise<AuthResponse> {
  const { data } = await api.post<AuthResponse>('/api/auth/login', credentials);
  return data;
}

export async function register(credentials: AuthRequest): Promise<AuthResponse> {
  const { data } = await api.post<AuthResponse>('/api/auth/register', credentials);
  return data;
}
