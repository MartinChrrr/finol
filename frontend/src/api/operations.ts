import api from './client';
import type { Operation, CreateOperationPayload } from '../types';

export async function getOperations(): Promise<Operation[]> {
  const { data } = await api.get<Operation[]>('/api/operations');
  return data;
}

export async function getOperationsByClient(clientId: number): Promise<Operation[]> {
  const { data } = await api.get<Operation[]>(`/api/operations/client/${clientId}`);
  return data;
}

export async function createOperation(payload: CreateOperationPayload): Promise<Operation> {
  const { data } = await api.post<Operation>('/api/operations', payload);
  return data;
}

export async function deleteOperation(id: number): Promise<void> {
  await api.delete(`/api/operations/${id}`);
}

export async function calculateOperation(id: number): Promise<Operation> {
  const { data } = await api.post<Operation>(`/api/operations/${id}/calculate`);
  return data;
}
