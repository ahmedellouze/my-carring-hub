"use client";

import { useState, FormEvent } from 'react';
import { useRouter } from 'next/navigation';

/**
 * Page de connexion pour les utilisateurs.
 * Gère l'authentification via l'API backend et la redirection.
 */
export default function LoginPage() {
  const [email, setEmail] = useState('admin@caring-hub.com');
  const [password, setPassword] = useState('123456');
  const [error, setError] = useState<string | null>(null);
  const [isLoading, setIsLoading] = useState(false);
  const router = useRouter();

  const handleSubmit = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setIsLoading(true);
    setError(null);

    // L'URL de l'API doit être dans une variable d'environnement
    const apiUrl = process.env.NEXT_PUBLIC_API_URL || 'http://10.80.25.10';

    try {
      const response = await fetch(`${apiUrl}/api/login`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: JSON.stringify({ email, password }),
      });

      const data = await response.json();

      if (response.ok) {
        // Connexion réussie
        const token = data.token || data.access_token;
        if (token) {
          // Stocker le token. Pour la production, préférez les cookies httpOnly.
          localStorage.setItem('jwt_token', token);
          // Redirection vers le tableau de bord
          router.push('/dashboard');
        } else {
          setError("Token d'authentification non reçu.");
        }
      } else {
        // Erreur de connexion
        setError(data.message || 'Email ou mot de passe incorrect.');
      }
    } catch (err) {
      setError('Une erreur réseau est survenue. Veuillez réessayer.');
      console.error('Login error:', err);
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div style={styles.container}>
      <div style={styles.loginBox}>
        <h1 style={styles.title}>My Caring Hubs</h1>
        <p style={styles.subtitle}>Connectez-vous à votre espace</p>
        <form onSubmit={handleSubmit}>
          <div style={styles.inputGroup}>
            <label htmlFor="email" style={styles.label}>Email</label>
            <input
              id="email"
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
              style={styles.input}
              placeholder="exemple@caring-hub.com"
            />
          </div>
          <div style={styles.inputGroup}>
            <label htmlFor="password" style={styles.label}>Mot de passe</label>
            <input
              id="password"
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
              style={styles.input}
            />
          </div>
          {error && <p style={styles.error}>{error}</p>}
          <button type="submit" disabled={isLoading} style={styles.button}>
            {isLoading ? 'Connexion en cours...' : 'Se connecter'}
          </button>
        </form>
      </div>
    </div>
  );
}

// Styles basiques pour une meilleure présentation
const styles = {
  container: { display: 'flex', alignItems: 'center', justifyContent: 'center', height: '100vh', backgroundColor: '#f0f2f5' },
  loginBox: { padding: '40px', backgroundColor: 'white', borderRadius: '8px', boxShadow: '0 4px 12px rgba(0,0,0,0.1)', width: '100%', maxWidth: '400px' },
  title: { textAlign: 'center' as const, color: '#1a202c', marginBottom: '10px' },
  subtitle: { textAlign: 'center' as const, color: '#718096', marginTop: 0, marginBottom: '30px' },
  inputGroup: { marginBottom: '20px' },
  label: { display: 'block', marginBottom: '5px', color: '#4a5568', fontWeight: 'bold' },
  input: { width: '100%', padding: '10px', borderRadius: '4px', border: '1px solid #cbd5e0' },
  button: { width: '100%', padding: '12px', backgroundColor: '#4299e1', color: 'white', border: 'none', borderRadius: '4px', cursor: 'pointer', fontSize: '16px', fontWeight: 'bold' },
  error: { color: 'red', textAlign: 'center' as const, marginBottom: '15px' },
};

