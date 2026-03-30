import { useState } from 'react';
import { calculateOperation, deleteOperation } from '../api/operations';
import type { Operation } from '../types';

interface Props {
  operations: Operation[];
  onRefresh: () => void;
}

const STATUS_STYLES: Record<string, string> = {
  PENDING: 'bg-yellow-100 text-yellow-800',
  CALCULATED: 'bg-green-100 text-green-800',
  ERROR: 'bg-red-100 text-red-800',
};

const STATUS_LABELS: Record<string, string> = {
  PENDING: 'En attente',
  CALCULATED: 'Calculé',
  ERROR: 'Erreur',
};

export default function OperationTable({ operations, onRefresh }: Props) {
  const [calculatingId, setCalculatingId] = useState<number | null>(null);

  const handleCalculate = async (id: number) => {
    setCalculatingId(id);
    try {
      await calculateOperation(id);
      onRefresh();
    } finally {
      setCalculatingId(null);
    }
  };

  const handleDelete = async (id: number) => {
    if (!confirm('Supprimer cette opération ?')) return;
    await deleteOperation(id);
    onRefresh();
  };

  return (
    <table className="w-full bg-white rounded shadow">
      <thead>
        <tr className="bg-gray-50 text-left text-sm font-semibold text-gray-600">
          <th className="px-4 py-3">Client</th>
          <th className="px-4 py-3">Type</th>
          <th className="px-4 py-3">Montant</th>
          <th className="px-4 py-3">Taux</th>
          <th className="px-4 py-3">Durée</th>
          <th className="px-4 py-3">Résultat</th>
          <th className="px-4 py-3">Statut</th>
          <th className="px-4 py-3">Actions</th>
        </tr>
      </thead>
      <tbody>
        {operations.map((op) => (
          <tr key={op.id} className="border-b border-gray-200 hover:bg-gray-50">
            <td className="px-4 py-3">{op.client.firstName} {op.client.lastName}</td>
            <td className="px-4 py-3">{op.operationType}</td>
            <td className="px-4 py-3">{op.amount.toLocaleString()}</td>
            <td className="px-4 py-3">{(op.rate * 100).toFixed(2)}%</td>
            <td className="px-4 py-3">{op.durationMonths ?? '—'}</td>
            <td className="px-4 py-3">{op.status === 'CALCULATED' ? op.result?.toLocaleString() : '—'}</td>
            <td className="px-4 py-3">
              <span className={`px-2 py-1 rounded text-xs font-medium ${STATUS_STYLES[op.status]}`}>
                {STATUS_LABELS[op.status] ?? op.status}
              </span>
            </td>
            <td className="px-4 py-3 flex gap-2">
              {op.status === 'PENDING' && (
                <button
                  onClick={() => handleCalculate(op.id)}
                  disabled={calculatingId === op.id}
                  className="bg-blue-600 text-white px-3 py-1 rounded hover:bg-blue-700 text-sm disabled:opacity-50"
                >
                  {calculatingId === op.id ? '...' : 'Calculer'}
                </button>
              )}
              <button
                onClick={() => handleDelete(op.id)}
                className="bg-red-600 text-white px-3 py-1 rounded hover:bg-red-700 text-sm"
              >
                Supprimer
              </button>
            </td>
          </tr>
        ))}
        {operations.length === 0 && (
          <tr>
            <td colSpan={8} className="px-4 py-6 text-center text-gray-400">Aucune opération pour le moment</td>
          </tr>
        )}
      </tbody>
    </table>
  );
}
