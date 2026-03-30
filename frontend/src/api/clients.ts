import api from './client';
import type { Client } from '../types';

export async function getClients(): Promise<Client[]> {
  const { data } = await api.get<Client[]>('/api/clients');
  return data;
}

export async function getClient(id: number): Promise<Client> {
  const { data } = await api.get<Client>(`/api/clients/${id}`);
  return data;
}

export async function createClient(client: Omit<Client, 'id'>): Promise<Client> {
  const { data } = await api.post<Client>('/api/clients', client);
  return data;
}

export async function updateClient(id: number, client: Omit<Client, 'id'>): Promise<Client> {
  const { data } = await api.put<Client>(`/api/clients/${id}`, client);
  return data;
}

export async function deleteClient(id: number): Promise<void> {
  await api.delete(`/api/clients/${id}`);
}
