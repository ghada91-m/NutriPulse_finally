import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Alert, Box, Divider, FormControl, InputLabel, MenuItem, Select,
  TextField, Typography,
} from '@mui/material';
import { register as registerApi } from '../api/authApi';
import { useAuth } from '../contexts/AuthContext';
import AuthCard from '../components/AuthCard';
import AuthNavButton from '../components/AuthNavButton';
import PasswordField from '../components/PasswordField';
import SubmitButton from '../components/SubmitButton';
import { extractErrorMessage } from '../utils/apiError';

const TEXT_FIELDS = [
  { name: 'userName', label: 'Username', type: 'text', autoComplete: 'username' },
  { name: 'email', label: 'Email', type: 'email', autoComplete: 'email' },
  { name: 'age', label: 'Age', type: 'number', autoComplete: 'off', inputProps: { min: 1, max: 120 } },
];

const GENDER_OPTIONS = [
  { value: 0, label: 'Male' },
  { value: 1, label: 'Female' },
];

const GOAL_OPTIONS = [
  { value: 0, label: 'Weight Loss' },
  { value: 1, label: 'Maintenance' },
  { value: 2, label: 'Weight Gain' },
];

const INITIAL_FORM = {
  userName: '', email: '', age: '',
  gender: '', weightKg: '', heightCm: '', goal: '',
  password: '', confirmPassword: '',
};

export default function RegisterPage() {
  const navigate = useNavigate();
  const { login } = useAuth();

  const [form, setForm] = useState(INITIAL_FORM);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const passwordMismatch =
    form.confirmPassword.length > 0 && form.password !== form.confirmPassword;

  const isFormValid =
    form.userName &&
    form.email &&
    form.age &&
    form.password &&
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
      const { data } = await registerApi({
        userName: form.userName,
        email: form.email,
        password: form.password,
        age: Number(form.age),
        gender: form.gender === '' ? null : Number(form.gender),
        weightKg: form.weightKg ? Number(form.weightKg) : null,
        heightCm: form.heightCm ? Number(form.heightCm) : null,
        goal: form.goal === '' ? null : Number(form.goal),
      });
      login(data.token, data.roles ?? []);
      navigate('/', { replace: true });
    } catch (err) {
      setError(extractErrorMessage(err));
    } finally {
      setLoading(false);
    }
  };

  return (
    <AuthCard>
      <Divider sx={{ mb: 3 }}>
        <Typography variant="caption" color="text.secondary">
          Create your account
        </Typography>
      </Divider>

      {error && (
        <Alert severity="error" sx={{ mb: 2 }}>
          {error}
        </Alert>
      )}

      <Box component="form" onSubmit={handleSubmit} noValidate>
        {TEXT_FIELDS.map(({ name, label, type, autoComplete, inputProps }, index) => (
          <TextField
            key={name}
            name={name}
            label={label}
            type={type}
            value={form[name]}
            onChange={handleChange}
            fullWidth
            required
            autoComplete={autoComplete}
            autoFocus={index === 0}
            {...(inputProps ? { slotProps: { htmlInput: inputProps } } : {})}
            sx={{ mb: 2 }}
          />
        ))}

        <FormControl fullWidth sx={{ mb: 2 }}>
          <InputLabel>Gender (optional)</InputLabel>
          <Select name="gender" value={form.gender} label="Gender (optional)" onChange={handleChange}>
            {GENDER_OPTIONS.map((option) => (
              <MenuItem key={option.value} value={option.value}>
                {option.label}
              </MenuItem>
            ))}
          </Select>
        </FormControl>

        <TextField
          name="weightKg"
          label="Weight (kg) — optional"
          type="number"
          value={form.weightKg}
          onChange={handleChange}
          fullWidth
          slotProps={{ htmlInput: { min: 1, max: 500 } }}
          sx={{ mb: 2 }}
        />

        <TextField
          name="heightCm"
          label="Height (cm) — optional"
          type="number"
          value={form.heightCm}
          onChange={handleChange}
          fullWidth
          slotProps={{ htmlInput: { min: 1, max: 300 } }}
          sx={{ mb: 2 }}
        />

        <FormControl fullWidth sx={{ mb: 1 }}>
          <InputLabel>Goal (optional)</InputLabel>
          <Select name="goal" value={form.goal} label="Goal (optional)" onChange={handleChange}>
            {GOAL_OPTIONS.map((option) => (
              <MenuItem key={option.value} value={option.value}>
                {option.label}
              </MenuItem>
            ))}
          </Select>
        </FormControl>

        <Typography variant="caption" color="text.secondary" sx={{ display: 'block', mb: 3 }}>
          Providing your health details lets us auto-assign the best dietary plan for you.
        </Typography>

        <PasswordField
          name="password"
          label="Password"
          value={form.password}
          onChange={handleChange}
          autoComplete="new-password"
          sx={{ mb: 2 }}
        />

        <PasswordField
          name="confirmPassword"
          label="Confirm Password"
          value={form.confirmPassword}
          onChange={handleChange}
          autoComplete="new-password"
          error={passwordMismatch}
          helperText={passwordMismatch ? 'Passwords do not match.' : ''}
          sx={{ mb: 3 }}
        />

        <SubmitButton loading={loading} disabled={!isFormValid}>
          Create Account
        </SubmitButton>
      </Box>

      <AuthNavButton to="/login">Back to Sign In</AuthNavButton>
    </AuthCard>
  );
}
