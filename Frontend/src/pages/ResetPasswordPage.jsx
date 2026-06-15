import { useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import {
  Alert,
  Box,
  Divider,
  TextField,
  Typography,
} from '@mui/material';
import CheckCircleOutlineIcon from '@mui/icons-material/CheckCircleOutlined';
import { resetPassword as resetPasswordApi } from '../api/authApi';
import { extractErrorMessage } from '../utils/apiError';
import AuthCard from '../components/AuthCard';
import AuthNavButton from '../components/AuthNavButton';
import PasswordField from '../components/PasswordField';
import SubmitButton from '../components/SubmitButton';

const INITIAL_FORM = { email: '', code: '', newPassword: '', confirmPassword: '' };

export default function ResetPasswordPage() {
  const navigate = useNavigate();
  const location = useLocation();

  const [form, setForm] = useState({
    ...INITIAL_FORM,
    email: location.state?.email ?? '',
  });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [succeeded, setSucceeded] = useState(false);

  const passwordMismatch =
    form.confirmPassword.length > 0 && form.newPassword !== form.confirmPassword;

  const isFormValid =
    form.email &&
    form.code.trim().length === 6 &&
    form.newPassword &&
    form.confirmPassword &&
    !passwordMismatch;

  const handleChange = (e) => {
    const { name, value } = e.target;
    setForm((prev) => ({ ...prev, [name]: value }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!isFormValid) return;
    setError('');
    setLoading(true);

    try {
      await resetPasswordApi({
        email: form.email,
        code: form.code.trim(),
        newPassword: form.newPassword,
      });
      setSucceeded(true);
    } catch (err) {
      setError(extractErrorMessage(err));
    } finally {
      setLoading(false);
    }
  };

  if (succeeded) {
    return (
      <AuthCard>
        <Box sx={{ textAlign: 'center', py: 2 }}>
          <CheckCircleOutlineIcon sx={{ fontSize: 56, color: 'primary.main', mb: 2 }} />
          <Typography variant="h6" fontWeight={700} gutterBottom>
            Password reset!
          </Typography>
          <Typography variant="body2" color="text.secondary" sx={{ mb: 4 }}>
            Your password has been changed successfully. You can now sign in with
            your new password.
          </Typography>
          <AuthNavButton to="/login">Go to Sign In</AuthNavButton>
        </Box>
      </AuthCard>
    );
  }

  return (
    <AuthCard>
      <Divider sx={{ mb: 3 }}>
        <Typography variant="caption" color="text.secondary">
          Enter your reset code
        </Typography>
      </Divider>

      <Typography variant="body2" color="text.secondary" sx={{ mb: 3 }}>
        Enter the 6-digit code sent to your email along with your new password.
      </Typography>

      {error && (
        <Alert severity="error" sx={{ mb: 2 }}>
          {error}
        </Alert>
      )}

      <Box component="form" onSubmit={handleSubmit} noValidate>
        <TextField
          name="email"
          label="Email"
          type="email"
          value={form.email}
          onChange={handleChange}
          fullWidth
          required
          autoComplete="email"
          sx={{ mb: 2 }}
        />

        <TextField
          name="code"
          label="6-digit Code"
          value={form.code}
          onChange={handleChange}
          fullWidth
          required
          autoFocus={!!form.email}
          inputProps={{ maxLength: 6, inputMode: 'numeric', pattern: '[0-9]*' }}
          sx={{ mb: 2 }}
        />

        <PasswordField
          name="newPassword"
          label="New Password"
          value={form.newPassword}
          onChange={handleChange}
          autoComplete="new-password"
          sx={{ mb: 2 }}
        />

        <PasswordField
          name="confirmPassword"
          label="Confirm New Password"
          value={form.confirmPassword}
          onChange={handleChange}
          autoComplete="new-password"
          error={passwordMismatch}
          helperText={passwordMismatch ? 'Passwords do not match.' : ''}
          sx={{ mb: 3 }}
        />

        <SubmitButton loading={loading} disabled={!isFormValid}>
          Reset Password
        </SubmitButton>
      </Box>

      <AuthNavButton to="/forgot-password">Resend Code</AuthNavButton>
    </AuthCard>
  );
}
