import { NavLink, Outlet, useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';

export default function Layout() {
  const { logout } = useAuth();
  const navigate = useNavigate();

  const handleLogout = () => {
    logout();
    navigate('/login');
  };

  const linkClass = ({ isActive }: { isActive: boolean }) =>
    `px-4 py-2 rounded ${isActive ? 'bg-gray-700' : 'hover:bg-gray-700'}`;

  return (
    <div className="min-h-screen bg-gray-100">
      <nav className="bg-gray-800 text-white flex items-center justify-between px-6 py-3">
        <div className="flex items-center gap-2">
          <span className="font-bold text-lg mr-6">Finol</span>
          <NavLink to="/clients" className={linkClass}>Clients</NavLink>
          <NavLink to="/operations" className={linkClass}>Opérations</NavLink>
        </div>
        <button
          onClick={handleLogout}
          className="px-4 py-2 rounded hover:bg-gray-700"
        >
          Déconnexion
        </button>
      </nav>
      <main className="max-w-6xl mx-auto px-4 py-6">
        <Outlet />
      </main>
    </div>
  );
}
