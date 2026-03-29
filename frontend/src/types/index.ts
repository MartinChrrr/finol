export interface Client {
  id: number;
  lastName: string;
  firstName: string;
  email: string;
}

export type OperationType = 'PRET' | 'COTIS' | 'INTERET' | 'PENALITE';
export type OperationStatus = 'PENDING' | 'CALCULATED' | 'ERROR';

export interface Operation {
  id: number;
  client: Client;
  operationType: OperationType;
  amount: number;
  rate: number;
  durationMonths: number | null;
  result: number | null;
  status: OperationStatus;
  createdAt: string;
}

export interface CreateOperationPayload {
  client: { id: number };
  operationType: OperationType;
  amount: number;
  rate: number;
  durationMonths: number | null;
}

export interface AuthRequest {
  username: string;
  password: string;
}

export interface AuthResponse {
  accessToken: string;
  refreshToken: string;
}
