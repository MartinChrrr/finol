import { useEffect, useState } from 'react';
import { getOperations } from '../api/operations';
import { getClients } from '../api/clients';
import OperationForm from '../components/OperationForm';
import OperationTable from '../components/OperationTable';
import type { Operation, Client } from '../types';

export default function OperationsPage() {
  const [operations, setOperations] = useState<Operation[]>([]);
  const [clients, setClients] = useState<Client[]>([]);
  const [loading, setLoading] = useState(true);

  const fetchData = async () => {
    setLoading(true);
    try {
      const [ops, cls] = await Promise.all([getOperations(), getClients()]);
      setOperations(ops);
      setClients(cls);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => { fetchData(); }, []);

  return (
    <div>
      <h2 className="text-xl font-bold mb-4">Opérations</h2>

      <OperationForm clients={clients} onCreated={fetchData} />

      {loading ? (
        <p className="text-gray-500">Chargement...</p>
      ) : (
        <OperationTable operations={operations} onRefresh={fetchData} />
      )}
    </div>
  );
}
