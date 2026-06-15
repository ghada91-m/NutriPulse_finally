import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Alert,
  Box,
  Button,
  Divider,
  TextField,
  Typography,
} from '@mui/material';
import CheckCircleOutlineIcon from '@mui/icons-material/CheckCircleOutlined';
import { forgotPassword as forgotPasswordApi } from '../api/authApi';
import { extractErrorMessage } from '../utils/apiError';
import AuthCard from '../components/AuthCard';
import AuthNavButton from '../components/AuthNavButton';
import SubmitButton from '../components/SubmitButton';

export default function ForgotPasswordPage() {
  const navigate = useNavigate();

  const [email, setEmail] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [submitted, setSubmitted] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    try {
      await forgotPasswordApi(email);
      setSubmitted(true);
    } catch (err) {
      setError(extractErrorMessage(err));
    } finally {
      setLoading(false);
    }
  };

  if (submitted) {
    return (
      <AuthCard>
        <Box sx={{ textAlign: 'center', py: 2 }}>
          <CheckCircleOutlineIcon sx={{ fontSize: 56, color: 'primary.main', mb: 2 }} />
          <Typography variant="h6" fontWeight={700} gutterBottom>
            Check your inbox
          </Typography>
          <Typography variant="body2" color="text.secondary" sx={{ mb: 4 }}>
            If <strong>{email}</strong> is registered, a 6-digit reset code has been
            sent. The code expires in 10 minutes.
          </Typography>
          <Button
            fullWidth
            variant="contained"
            size="large"
            onClick={() => navigate('/reset-password', { state: { email } })}
            sx={{ borderRadius: 2, py: 1.5, fontWeight: 600, mb: 2 }}
          >
            Enter Reset Code
          </Button>
          <AuthNavButton to="/login">Back to Sign In</AuthNavButton>
        </Box>
      </AuthCard>
    );
  }

  return (
    <AuthCard>
      <Divider sx={{ mb: 3 }}>
        <Typography variant="caption" color="text.secondary">
          Reset your password
        </Typography>
      </Divider>

      <Typography variant="body2" color="text.secondary" sx={{ mb: 3 }}>
        Enter your email address and we&apos;ll send you a 6-digit code to reset
        your password.
      </Typography>

      {error && (
        <Alert severity="error" sx={{ mb: 2 }}>
          {error}
        </Alert>
      )}

      <Box component="form" onSubmit={handleSubmit} noValidate>
        <TextField
          label="Email"
          type="email"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          fullWidth
          required
          autoComplete="email"
          autoFocus
          sx={{ mb: 3 }}
        />

        <SubmitButton loading={loading} disabled={!email}>
          Send Reset Code
        </SubmitButton>
      </Box>

      <AuthNavButton to="/login">Back to Sign In</AuthNavButton>
    </AuthCard>
  );
}
