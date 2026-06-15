import { useState, useEffect } from 'react';
import {
  Alert,
  Avatar,
  Box,
  Button,
  CircularProgress,
  Container,
  Dialog,
  DialogActions,
  DialogContent,
  DialogTitle,
  Divider,
  FormControl,
  IconButton,
  InputLabel,
  MenuItem,
  Paper,
  Select,
  TextField,
  Typography,
} from '@mui/material';
import { Close, Edit } from '@mui/icons-material';
import AppNavbar from '../components/AppNavbar';
import { useAuth } from '../contexts/AuthContext';
import { getProfile, updateProfile } from '../api/profileApi';
import { extractErrorMessage } from '../utils/apiError';

const GENDER_OPTIONS = [
  { value: 0, label: 'Male' },
  { value: 1, label: 'Female' },
];

const GOAL_OPTIONS = [
  { value: 0, label: 'Weight Loss' },
  { value: 1, label: 'Maintenance' },
  { value: 2, label: 'Weight Gain' },
];

const GENDER_LABELS = { 0: 'Male', 1: 'Female' };
const GOAL_LABELS = { 0: 'Weight Loss', 1: 'Maintenance', 2: 'Weight Gain' };

export default function ProfilePage() {
  const { token } = useAuth();
  const [profile, setProfile] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const [editOpen, setEditOpen] = useState(false);
  const [gender, setGender] = useState(0);
  const [age, setAge] = useState('');
  const [weightKg, setWeightKg] = useState('');
  const [heightCm, setHeightCm] = useState('');
  const [goal, setGoal] = useState(0);
  const [submitting, setSubmitting] = useState(false);
  const [submitError, setSubmitError] = useState(null);

  useEffect(() => {
    let cancelled = false;
    const fetch = async () => {
      setLoading(true);
      setError(null);
      try {
        const { data } = await getProfile(token);
        if (!cancelled) setProfile(data);
      } catch (err) {
        if (!cancelled) setError(extractErrorMessage(err));
      } finally {
        if (!cancelled) setLoading(false);
      }
    };
    fetch();
    return () => { cancelled = true; };
  }, [token]);

  const openEdit = () => {
    setGender(profile?.gender ?? 0);
    setAge(profile?.age || '');
    setWeightKg(profile?.weightKg ?? '');
    setHeightCm(profile?.heightCm ?? '');
    setGoal(profile?.goal ?? 0);
    setSubmitError(null);
    setEditOpen(true);
  };

  const closeEdit = () => {
    if (submitting) return;
    setEditOpen(false);
  };

  const handleSave = async () => {
    setSubmitting(true);
    setSubmitError(null);
    try {
      const { data } = await updateProfile(token, {
        gender: Number(gender),
        age: Number(age),
        weightKg: Number(weightKg),
        heightCm: Number(heightCm),
        goal: Number(goal),
      });
      setProfile(data);
      setEditOpen(false);
    } catch (err) {
      setSubmitError(extractErrorMessage(err));
    } finally {
      setSubmitting(false);
    }
  };

  const initials = profile?.userName
    ? profile.userName.slice(0, 2).toUpperCase()
    : '?';

  return (
    <Box sx={{ minHeight: '100vh', bgcolor: 'background.default' }}>
      <AppNavbar />
      <Container maxWidth="sm" sx={{ py: 4 }}>
        {loading && (
          <Box sx={{ display: 'flex', justifyContent: 'center', mt: 8 }}>
            <CircularProgress />
          </Box>
        )}
        {error && <Alert severity="error">{error}</Alert>}

        {!loading && profile && (
          <>
            {/* Profile Header */}
            <Paper
              elevation={0}
              sx={{ border: '1px solid', borderColor: 'divider', borderRadius: 3, p: 3, mb: 3 }}
            >
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
                <Avatar
                  sx={{
                    width: 64,
                    height: 64,
                    bgcolor: 'primary.main',
                    fontSize: 22,
                    fontWeight: 700,
                    flexShrink: 0,
                  }}
                >
                  {initials}
                </Avatar>
                <Box sx={{ flex: 1, minWidth: 0 }}>
                  <Typography variant="h5" fontWeight={700} noWrap>
                    {profile.userName}
                  </Typography>
                  <Typography variant="body2" color="text.secondary" noWrap>
                    {profile.email}
                  </Typography>
                </Box>
                <Button
                  variant="outlined"
                  size="small"
                  startIcon={<Edit fontSize="small" />}
                  onClick={openEdit}
                  sx={{ flexShrink: 0 }}
                >
                  Edit
                </Button>
              </Box>
            </Paper>

            {/* Health Metrics */}
            <Paper
              elevation={0}
              sx={{ border: '1px solid', borderColor: 'divider', borderRadius: 3, p: 3, mb: 3 }}
            >
              <Typography variant="subtitle1" fontWeight={700} sx={{ mb: 1.5 }}>
                Health Metrics
              </Typography>
              <Divider sx={{ mb: 1.5 }} />
              <MetricRow
                label="Gender"
                value={profile.gender != null ? GENDER_LABELS[profile.gender] : '—'}
              />
              <Divider sx={{ my: 1 }} />
              <MetricRow
                label="Age"
                value={profile.age ? `${profile.age} yrs` : '—'}
              />
              <Divider sx={{ my: 1 }} />
              <MetricRow
                label="Weight"
                value={profile.weightKg != null ? `${profile.weightKg} kg` : '—'}
              />
              <Divider sx={{ my: 1 }} />
              <MetricRow
                label="Height"
                value={profile.heightCm != null ? `${profile.heightCm} cm` : '—'}
              />
            </Paper>

            {/* Nutrition Goals */}
            <Paper
              elevation={0}
              sx={{ border: '1px solid', borderColor: 'divider', borderRadius: 3, p: 3 }}
            >
              <Typography variant="subtitle1" fontWeight={700} sx={{ mb: 1.5 }}>
                Nutrition Goals
              </Typography>
              <Divider sx={{ mb: 1.5 }} />
              <MetricRow
                label="Goal"
                value={profile.goal != null ? GOAL_LABELS[profile.goal] : '—'}
              />
              <Divider sx={{ my: 1 }} />
              <MetricRow
                label="BMR"
                value={profile.bmr != null ? `${Math.round(profile.bmr)} kcal/day` : '—'}
              />
              <Divider sx={{ my: 1 }} />
              <MetricRow
                label="Suggested Intake"
                value={
                  profile.suggestedCalories != null
                    ? `${Math.round(profile.suggestedCalories)} kcal/day`
                    : '—'
                }
              />
              {profile.calorieGoalNote && (
                <>
                  <Divider sx={{ mt: 1.5, mb: 1.5 }} />
                  <Typography variant="body2" color="text.secondary" fontStyle="italic">
                    {profile.calorieGoalNote}
                  </Typography>
                </>
              )}
              {!profile.bmr && (
                <Alert severity="info" sx={{ mt: 2 }}>
                  Complete your health profile to unlock BMR and calorie suggestions.
                </Alert>
              )}
            </Paper>
          </>
        )}
      </Container>

      {/* Edit Dialog */}
      <Dialog open={editOpen} onClose={closeEdit} fullWidth maxWidth="xs">
        <DialogTitle sx={{ pr: 6 }}>
          Edit Health Profile
          <IconButton
            size="small"
            onClick={closeEdit}
            disabled={submitting}
            sx={{ position: 'absolute', right: 12, top: 12 }}
          >
            <Close fontSize="small" />
          </IconButton>
        </DialogTitle>
        <DialogContent dividers>
          <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2, pt: 0.5 }}>
            {submitError && <Alert severity="error">{submitError}</Alert>}

            <FormControl fullWidth size="small">
              <InputLabel>Gender</InputLabel>
              <Select value={gender} label="Gender" onChange={(e) => setGender(e.target.value)}>
                {GENDER_OPTIONS.map((o) => (
                  <MenuItem key={o.value} value={o.value}>
                    {o.label}
                  </MenuItem>
                ))}
              </Select>
            </FormControl>

            <TextField
              label="Age (years)"
              type="number"
              size="small"
              fullWidth
              value={age}
              onChange={(e) => setAge(e.target.value)}
              slotProps={{ htmlInput: { min: 0, max: 150 } }}
            />

            <TextField
              label="Weight (kg)"
              type="number"
              size="small"
              fullWidth
              value={weightKg}
              onChange={(e) => setWeightKg(e.target.value)}
              slotProps={{ htmlInput: { min: 1, max: 500, step: 0.1 } }}
            />

            <TextField
              label="Height (cm)"
              type="number"
              size="small"
              fullWidth
              value={heightCm}
              onChange={(e) => setHeightCm(e.target.value)}
              slotProps={{ htmlInput: { min: 1, max: 300, step: 0.1 } }}
            />

            <FormControl fullWidth size="small">
              <InputLabel>Goal</InputLabel>
              <Select value={goal} label="Goal" onChange={(e) => setGoal(e.target.value)}>
                {GOAL_OPTIONS.map((o) => (
                  <MenuItem key={o.value} value={o.value}>
                    {o.label}
                  </MenuItem>
                ))}
              </Select>
            </FormControl>
          </Box>
        </DialogContent>
        <DialogActions sx={{ px: 3, py: 2, gap: 1 }}>
          <Button onClick={closeEdit} disabled={submitting} variant="outlined" size="small">
            Cancel
          </Button>
          <Button
            onClick={handleSave}
            disabled={submitting}
            variant="contained"
            size="small"
            sx={{ minWidth: 80 }}
          >
            {submitting ? <CircularProgress size={16} color="inherit" /> : 'Save'}
          </Button>
        </DialogActions>
      </Dialog>
    </Box>
  );
}

function MetricRow({ label, value }) {
  return (
    <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
      <Typography variant="body2" color="text.secondary">
        {label}
      </Typography>
      <Typography variant="body2" fontWeight={600}>
        {value}
      </Typography>
    </Box>
  );
}
