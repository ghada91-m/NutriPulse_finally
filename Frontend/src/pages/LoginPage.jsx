import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Alert, Box, Divider, TextField, Typography } from '@mui/material';
import { login as loginApi } from '../api/authApi';
import { useAuth } from '../contexts/AuthContext';
import AuthCard from '../components/AuthCard';
import AuthNavButton from '../components/AuthNavButton';
import PasswordField from '../components/PasswordField';
import SubmitButton from '../components/SubmitButton';

export default function LoginPage() {
  const navigate = useNavigate();
  const { login } = useAuth();

  const [identifier, setIdentifier] = useState('user@nutripulse.local');
  const [password, setPassword] = useState('User@12345');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const isEmail = identifier.includes('@');

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    const credentials = isEmail
      ? { email: identifier, password }
      : { userName: identifier, password };

    try {
      const { data } = await loginApi(credentials);
      const userRoles = data.roles ?? [];
      login(data.token, userRoles);
      navigate(userRoles.includes('Admin') ? '/admin' : '/', { replace: true });

    } catch (err) {
      const message =
        err.response?.data?.message ??
        err.response?.data?.Message ??
        'Something went wrong. Please try again.';
      setError(message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <AuthCard>
      <Divider sx={{ mb: 3 }}>
        <Typography variant="caption" color="text.secondary">
          Sign in to your account
        </Typography>
      </Divider>

      {error && (
        <Alert severity="error" sx={{ mb: 2 }}>
          {error}
        </Alert>
      )}

      <Box component="form" onSubmit={handleSubmit} noValidate>
        <TextField
          label="Email or Username"
          value={identifier}
          onChange={(e) => setIdentifier(e.target.value)}
          fullWidth
          required
          autoComplete="username"
          autoFocus
          sx={{ mb: 2 }}
        />

        <PasswordField
          name="password"
          label="Password"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          autoComplete="current-password"
          sx={{ mb: 1 }}
        />

        <Typography
          variant="body2"
          color="primary"
          sx={{ textAlign: 'right', cursor: 'pointer', fontWeight: 600, mb: 3 }}
          onClick={() => navigate('/forgot-password')}
        >
          Forgot password?
        </Typography>

        <SubmitButton loading={loading} disabled={!identifier || !password}>
          Sign In
        </SubmitButton>
      </Box>

      <AuthNavButton to="/register">Create an account</AuthNavButton>
    </AuthCard>
  );
}
