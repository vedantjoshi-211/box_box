import { createContext, useContext, useEffect, useRef, useState } from 'react';
import { signInWithEmailAndPassword, signOut, onAuthStateChanged, setPersistence, browserSessionPersistence } from 'firebase/auth';
import { auth } from '../services/firebase';
import { authApi } from '../services/api';

const AuthContext = createContext(null);

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const verifyingRef = useRef(false);

  useEffect(() => {
    setPersistence(auth, browserSessionPersistence).catch((err) => {
      console.warn('Persistence error:', err);
    });
    const unsubscribe = onAuthStateChanged(auth, (firebaseUser) => {
      if (verifyingRef.current) return;
      setUser(firebaseUser);
      setLoading(false);
    });
    return unsubscribe;
  }, []);

  const login = async (email, password) => {
    setError(null);
    verifyingRef.current = true;
    try {
      const result = await signInWithEmailAndPassword(auth, email, password);
      try {
        await authApi.verify();
      } catch (verifyErr) {
        await signOut(auth);
        verifyingRef.current = false;
        setUser(null);
        const status = verifyErr.response?.status;
        const serverMsg = verifyErr.response?.data?.error;
        const msg =
          status === 403
            ? 'Not authorized as Admin. Verify ADMIN_UID matches this Firebase user UID on Render.'
            : serverMsg || 'Could not verify admin session with backend. Check VITE_API_URL and backend status.';
        setError(msg);
        throw new Error(msg);
      }
      verifyingRef.current = false;
      setUser(result.user);
      setLoading(false);
      return result.user;
    } catch (err) {
      verifyingRef.current = false;
      const messages = {
        'auth/invalid-credential': 'Invalid email or password',
        'auth/user-not-found': 'No admin account found',
        'auth/wrong-password': 'Incorrect password',
        'auth/too-many-requests': 'Too many attempts. Please try again later.',
      };
      const msg = messages[err.code] || err.message;
      setError(msg);
      throw new Error(msg);
    }
  };

  const logout = async () => {
    await signOut(auth);
  };

  return (
    <AuthContext.Provider value={{ user, loading, error, login, logout }}>
      {children}
    </AuthContext.Provider>
  );
};

export const useAuth = () => {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
};
