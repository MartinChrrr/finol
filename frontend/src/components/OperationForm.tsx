import { useState, type FormEvent } from 'react';
import { createOperation } from '../api/operations';
import type { Client, OperationType } from '../types';

interface Props {
  clients: Client[];
  onCreated: () => void;
}

const OPERATION_TYPES: { value: OperationType; label: string }[] = [
  { value: 'PRET', label: 'Prêt' },
  { value: 'COTIS', label: 'Cotisation assurance' },
  { value: 'INTERET', label: 'Intérêts composés' },
  { value: 'PENALITE', label: 'Pénalité de retard' },
];

export default function OperationForm({ clients, onCreated }: Props) {
  const [clientId, setClientId] = useState('');
  const [operationType, setOperationType] = useState<OperationType>('PRET');
  const [amount, setAmount] = useState('');
  const [rate, setRate] = useState('');
  const [durationMonths, setDurationMonths] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError('');
    try {
      await createOperation({
        client: { id: Number(clientId) },
        operationType,
        amount: Number(amount),
        rate: Number(rate) / 100,
        durationMonths: durationMonths ? Number(durationMonths) : null,
      });
      setClientId('');
      setAmount('');
      setRate('');
      setDurationMonths('');
      onCreated();
    } catch {
      setError("Erreur lors de la création de l'opération");
    } finally {
      setLoading(false);
    }
  };

  return (
    <form onSubmit={handleSubmit} className="bg-white rounded shadow p-4 mb-4 space-y-3">
      <h3 className="font-semibold text-lg">Nouvelle opération</h3>
      <div className="grid grid-cols-5 gap-3">
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">Client</label>

          <select
            value={clientId}
            onChange={(e) => setClientId(e.target.value)}
            required
            className="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
          >
            <option value="">Sélectionner...</option>
            {clients.map((c) => (
              <option key={c.id} value={c.id}>{c.firstName} {c.lastName}</option>
            ))}
          </select>
        </div>
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">Type</label>
          <select
            value={operationType}
            onChange={(e) => setOperationType(e.target.value as OperationType)}
            className="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
          >
            {OPERATION_TYPES.map((t) => (
              <option key={t.value} value={t.value}>{t.label}</option>
            ))}
          </select>
        </div>
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">Montant</label>
          <input
            type="number"
            step="0.01"
            value={amount}
            onChange={(e) => setAmount(e.target.value)}
            required
            className="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
          />
        </div>
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">Taux (%)</label>
          <input
            type="number"
            step="0.01"
            value={rate}
            onChange={(e) => setRate(e.target.value)}
            required
            className="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
          />
        </div>
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">Durée (mois)</label>
          <input
            type="number"
            value={durationMonths}
            onChange={(e) => setDurationMonths(e.target.value)}
            className="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
          />
        </div>
      </div>
      {error && <p className="text-red-600 text-sm">{error}</p>}
      <button
        type="submit"
        disabled={loading}
        className="bg-blue-600 text-white px-4 py-2 rounded hover:bg-blue-700 disabled:opacity-50"
      >
        {loading ? '...' : 'Créer'}
      </button>
    </form>
  );
}
