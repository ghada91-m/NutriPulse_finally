import { useState, useEffect } from 'react';
import {
  Alert,
  Avatar,
  Box,
  Button,
  CircularProgress,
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
  Select as MuiSelect,
  TextField,
  Tooltip,
  Typography,
} from '@mui/material';
import { DeleteRounded, Edit, PeopleAlt } from '@mui/icons-material';
import { PieChart, Pie, Cell, Tooltip as ChartTooltip, Legend, ResponsiveContainer } from 'recharts';
import {
  getUserCount,
  getGoalDistribution,
  getGenderDistribution,
  getUsers,
  updateUser,
  deleteUser,
} from '../../api/adminApi';
import { CLR, avatarColor } from './utils';

/* ─────────────────────────────────────────
 * Edit User Dialog
 * ───────────────────────────────────────── */
function EditUserDialog({ user, open, onClose, onSaved }) {
  const [form, setForm] = useState({
    userName: '', email: '', age: '', gender: '', goal: '', weightKg: '', heightCm: '',
  });
  const [saving, setSaving] = useState(false);
  const [error, setError]   = useState('');

  useEffect(() => {
    if (user) {
      setForm({
        userName: user.userName ?? '',
        email:    user.email    ?? '',
        age:      user.age      ?? '',
        gender:   user.gender   ?? '',
        goal:     user.goal     ?? '',
        weightKg: user.weightKg ?? '',
        heightCm: user.heightCm ?? '',
      });
      setError('');
    }
  }, [user]);

  const set = (field) => (e) => setForm((f) => ({ ...f, [field]: e.target.value }));

  const handleSave = async () => {
    setSaving(true);
    setError('');
    try {
      await updateUser(user.id, {
        userName: form.userName,
        email:    form.email,
        age:      Number(form.age) || 0,
        gender:   form.gender   || null,
        goal:     form.goal     || null,
        weightKg: form.weightKg !== '' ? Number(form.weightKg) : null,
        heightCm: form.heightCm !== '' ? Number(form.heightCm) : null,
      });
      onSaved();
    } catch (err) {
      const data = err?.response?.data;
      setError(
        data?.message ||
        (Array.isArray(data?.errors) ? data.errors.join(', ') : null) ||
        'Failed to save changes.',
      );
    } finally {
      setSaving(false);
    }
  };

  return (
    <Dialog open={open} onClose={saving ? undefined : onClose} maxWidth="sm" fullWidth>
      <DialogTitle fontWeight={800}>Edit User</DialogTitle>
      <DialogContent sx={{ display: 'flex', flexDirection: 'column', gap: 2, pt: '16px !important' }}>
        {error && <Alert severity="error">{error}</Alert>}
        <Box sx={{ display: 'flex', gap: 2 }}>
          <TextField label="Username" value={form.userName} onChange={set('userName')} size="small" fullWidth required />
          <TextField label="Email" type="email" value={form.email} onChange={set('email')} size="small" fullWidth required />
        </Box>
        <TextField label="Age" type="number" value={form.age} onChange={set('age')} size="small" inputProps={{ min: 0, max: 150 }} />
        <Box sx={{ display: 'flex', gap: 2 }}>
          <FormControl size="small" fullWidth>
            <InputLabel>Gender</InputLabel>
            <MuiSelect label="Gender" value={form.gender} onChange={set('gender')}>
              <MenuItem value=""><em>Not set</em></MenuItem>
              <MenuItem value="Male">Male</MenuItem>
              <MenuItem value="Female">Female</MenuItem>
            </MuiSelect>
          </FormControl>
          <FormControl size="small" fullWidth>
            <InputLabel>Goal</InputLabel>
            <MuiSelect label="Goal" value={form.goal} onChange={set('goal')}>
              <MenuItem value=""><em>Not set</em></MenuItem>
              <MenuItem value="WeightLoss">Weight Loss</MenuItem>
              <MenuItem value="Maintenance">Maintenance</MenuItem>
              <MenuItem value="WeightGain">Weight Gain</MenuItem>
            </MuiSelect>
          </FormControl>
        </Box>
        <Box sx={{ display: 'flex', gap: 2 }}>
          <TextField label="Weight (kg)" type="number" value={form.weightKg} onChange={set('weightKg')} size="small" fullWidth inputProps={{ min: 1, max: 500, step: 0.1 }} />
          <TextField label="Height (cm)" type="number" value={form.heightCm} onChange={set('heightCm')} size="small" fullWidth inputProps={{ min: 1, max: 300, step: 0.1 }} />
        </Box>
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2, gap: 1 }}>
        <Button onClick={onClose} disabled={saving} sx={{ color: CLR.onSurfaceVar }}>Cancel</Button>
        <Button
          variant="contained"
          onClick={handleSave}
          disabled={saving || !form.userName || !form.email}
          sx={{ bgcolor: CLR.primary, '&:hover': { bgcolor: CLR.primaryDim }, minWidth: 90 }}
        >
          {saving ? <CircularProgress size={18} color="inherit" /> : 'Save'}
        </Button>
      </DialogActions>
    </Dialog>
  );
}

/* ─────────────────────────────────────────
 * Delete Confirm Dialog
 * ───────────────────────────────────────── */
function DeleteConfirmDialog({ user, open, onClose, onConfirm, loading }) {
  return (
    <Dialog open={open} onClose={loading ? undefined : onClose} maxWidth="xs" fullWidth>
      <DialogTitle fontWeight={800}>Delete User</DialogTitle>
      <DialogContent>
        <Typography variant="body2">
          Are you sure you want to delete <strong>{user?.userName}</strong>? This cannot be undone.
        </Typography>
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2, gap: 1 }}>
        <Button onClick={onClose} disabled={loading} sx={{ color: CLR.onSurfaceVar }}>Cancel</Button>
        <Button variant="contained" color="error" onClick={onConfirm} disabled={loading} sx={{ minWidth: 90 }}>
          {loading ? <CircularProgress size={18} color="inherit" /> : 'Delete'}
        </Button>
      </DialogActions>
    </Dialog>
  );
}

/* ─────────────────────────────────────────
 * Page
 * ───────────────────────────────────────── */
export default function AdminOverviewPage() {
  const [userCount,    setUserCount]    = useState(null);
  const [countLoading, setCountLoading] = useState(true);
  const [countError,   setCountError]   = useState(false);

  const [goalData,    setGoalData]    = useState([]);
  const [goalLoading, setGoalLoading] = useState(true);

  const [genderData,    setGenderData]    = useState([]);
  const [genderLoading, setGenderLoading] = useState(true);

  const [users,        setUsers]        = useState([]);
  const [usersLoading, setUsersLoading] = useState(true);
  const [editTarget,   setEditTarget]   = useState(null);
  const [deleteTarget, setDeleteTarget] = useState(null);
  const [deleteLoading, setDeleteLoading] = useState(false);

  const fetchUsers = () =>
    getUsers().then((res) => setUsers(res.data.users)).catch(() => {});

  useEffect(() => {
    getUserCount()
      .then((res) => setUserCount(res.data.count))
      .catch(() => setCountError(true))
      .finally(() => setCountLoading(false));

    getGoalDistribution()
      .then((res) =>
        setGoalData(
          res.data.map((d) => ({
            name:
              d.goal === 'WeightLoss' ? 'Weight Loss'
              : d.goal === 'WeightGain' ? 'Weight Gain'
              : 'Maintenance',
            value: d.count,
          }))
        )
      )
      .finally(() => setGoalLoading(false));

    getGenderDistribution()
      .then((res) => setGenderData(res.data.map((d) => ({ name: d.gender, value: d.count }))))
      .finally(() => setGenderLoading(false));

    getUsers()
      .then((res) => setUsers(res.data.users))
      .catch(() => {})
      .finally(() => setUsersLoading(false));
  }, []);

  const handleDeleteConfirm = async () => {
    if (!deleteTarget) return;
    setDeleteLoading(true);
    try {
      await deleteUser(deleteTarget.id);
      setUsers((prev) => prev.filter((u) => u.id !== deleteTarget.id));
      setUserCount((c) => (c !== null ? c - 1 : c));
      setDeleteTarget(null);
    } catch {
      // keep dialog open so admin can retry
    } finally {
      setDeleteLoading(false);
    }
  };

  const handleEditSaved = () => {
    setEditTarget(null);
    fetchUsers();
  };

  return (
    <Box sx={{ p: { xs: 2, md: 4 }, display: 'flex', flexDirection: 'column', gap: 4 }}>

      {/* ── Stats row ── */}
      <Box sx={{ display: 'flex', gap: 3, flexWrap: 'wrap' }}>
        <Paper
          elevation={0}
          sx={{
            flex: '1 1 220px',
            maxWidth: 300,
            borderRadius: 3,
            p: 3,
            bgcolor: CLR.surfaceLowest,
            boxShadow: '0 4px 24px rgba(18,109,58,0.07)',
            display: 'flex',
            alignItems: 'center',
            gap: 2,
            border: `1px solid ${CLR.primaryContainer}`,
            position: 'relative',
            overflow: 'hidden',
            transition: 'box-shadow 0.2s',
            '&:hover': { boxShadow: '0 8px 32px rgba(18,109,58,0.13)' },
          }}
        >
          <Box sx={{ position: 'absolute', right: -18, top: -18, width: 90, height: 90, borderRadius: '50%', bgcolor: CLR.primaryContainer, opacity: 0.35 }} />
          <Box sx={{ width: 48, height: 48, borderRadius: 2, bgcolor: '#e8f5e9', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
            <PeopleAlt sx={{ color: CLR.primary, fontSize: 26 }} />
          </Box>
          <Box>
            <Typography variant="caption" sx={{ color: CLR.onSurfaceVar, fontWeight: 600, textTransform: 'uppercase', letterSpacing: 0.8 }}>
              Registered Users
            </Typography>
            <Typography variant="h4" fontWeight={900} sx={{ color: countError ? 'error.main' : CLR.onSurface, letterSpacing: -1, lineHeight: 1.1, mt: 0.25 }}>
              {countLoading ? '—' : countError ? 'Error' : userCount.toLocaleString()}
            </Typography>
          </Box>
        </Paper>
      </Box>

      {/* ── Distribution Charts ── */}
      <Box sx={{ display: 'flex', gap: 3, flexWrap: 'wrap' }}>
        <Paper elevation={0} sx={{ flex: '1 1 320px', borderRadius: 3, p: 3, bgcolor: CLR.surfaceLowest, boxShadow: '0 4px 24px rgba(18,109,58,0.07)', border: `1px solid ${CLR.primaryContainer}` }}>
          <Typography variant="subtitle2" fontWeight={800} sx={{ color: CLR.onSurface, mb: 0.5, letterSpacing: -0.2 }}>Goal Distribution</Typography>
          <Typography variant="caption" sx={{ color: CLR.onSurfaceVar }}>Users by fitness goal (profile complete)</Typography>
          {goalLoading ? (
            <Box sx={{ height: 220, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <Typography variant="body2" color="text.secondary">Loading…</Typography>
            </Box>
          ) : goalData.every((d) => d.value === 0) ? (
            <Box sx={{ height: 220, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <Typography variant="body2" color="text.secondary">No profile data yet</Typography>
            </Box>
          ) : (
            <ResponsiveContainer width="100%" height={220}>
              <PieChart>
                <Pie data={goalData} cx="50%" cy="50%" innerRadius={55} outerRadius={85} paddingAngle={3} dataKey="value"
                  label={({ value, percent }) => `${value} (${Math.round(percent * 100)}%)`}
                  labelLine={{ stroke: CLR.outlineVar }}
                >
                  {goalData.map((entry, index) => (
                    <Cell key={entry.name} fill={['#126d3a', '#60b97a', '#a0f5b4'][index % 3]} />
                  ))}
                </Pie>
                <ChartTooltip formatter={(value, name) => [`${value} users`, name]} contentStyle={{ borderRadius: 10, border: `1px solid ${CLR.primaryContainer}`, fontSize: 13 }} />
                <Legend iconType="circle" iconSize={10} wrapperStyle={{ fontSize: 13, paddingTop: 8 }} />
              </PieChart>
            </ResponsiveContainer>
          )}
        </Paper>

        <Paper elevation={0} sx={{ flex: '1 1 320px', borderRadius: 3, p: 3, bgcolor: CLR.surfaceLowest, boxShadow: '0 4px 24px rgba(18,109,58,0.07)', border: `1px solid ${CLR.primaryContainer}` }}>
          <Typography variant="subtitle2" fontWeight={800} sx={{ color: CLR.onSurface, mb: 0.5, letterSpacing: -0.2 }}>Gender Distribution</Typography>
          <Typography variant="caption" sx={{ color: CLR.onSurfaceVar }}>Users by gender (profile complete)</Typography>
          {genderLoading ? (
            <Box sx={{ height: 220, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <Typography variant="body2" color="text.secondary">Loading…</Typography>
            </Box>
          ) : genderData.every((d) => d.value === 0) ? (
            <Box sx={{ height: 220, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <Typography variant="body2" color="text.secondary">No profile data yet</Typography>
            </Box>
          ) : (
            <ResponsiveContainer width="100%" height={220}>
              <PieChart>
                <Pie data={genderData} cx="50%" cy="50%" innerRadius={55} outerRadius={85} paddingAngle={3} dataKey="value"
                  label={({ value, percent }) => `${value} (${Math.round(percent * 100)}%)`}
                  labelLine={{ stroke: CLR.outlineVar }}
                >
                  {genderData.map((entry, index) => (
                    <Cell key={entry.name} fill={['#3b82f6', '#ec4899'][index % 2]} />
                  ))}
                </Pie>
                <ChartTooltip formatter={(value, name) => [`${value} users`, name]} contentStyle={{ borderRadius: 10, border: `1px solid ${CLR.primaryContainer}`, fontSize: 13 }} />
                <Legend iconType="circle" iconSize={10} wrapperStyle={{ fontSize: 13, paddingTop: 8 }} />
              </PieChart>
            </ResponsiveContainer>
          )}
        </Paper>
      </Box>

      {/* ── Manage Users ── */}
      <Box sx={{ maxWidth: 640 }}>
        <Box sx={{ mb: 2 }}>
          <Typography variant="h6" fontWeight={800} sx={{ color: CLR.onSurface, letterSpacing: -0.3 }}>
            Manage Users
          </Typography>
        </Box>

        <Paper elevation={0} sx={{ bgcolor: CLR.surfaceLowest, borderRadius: 3, overflow: 'hidden', boxShadow: '0 4px 24px rgba(0,0,0,0.02)', border: `1px solid ${CLR.outlineVar}26` }}>
          {usersLoading ? (
            <Box sx={{ py: 4, display: 'flex', justifyContent: 'center' }}>
              <CircularProgress size={28} sx={{ color: CLR.primary }} />
            </Box>
          ) : users.length === 0 ? (
            <Box sx={{ py: 4, textAlign: 'center' }}>
              <Typography variant="body2" color="text.secondary">No users found.</Typography>
            </Box>
          ) : (
            users.map((user, i, arr) => {
              const { bg, text } = avatarColor(user.id);
              return (
                <Box key={user.id}>
                  <Box
                    sx={{
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'space-between',
                      px: 2.5,
                      py: 2,
                      transition: 'background 0.15s',
                      '&:hover': { bgcolor: CLR.surfaceLow },
                    }}
                  >
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 2, minWidth: 0 }}>
                      <Avatar sx={{ width: 46, height: 46, bgcolor: bg, color: text, fontWeight: 700, fontSize: 14, flexShrink: 0 }}>
                        {user.userName?.slice(0, 2).toUpperCase()}
                      </Avatar>
                      <Box sx={{ minWidth: 0 }}>
                        <Typography variant="body2" fontWeight={700} sx={{ color: CLR.onSurface }} noWrap>
                          {user.userName}
                        </Typography>
                        <Typography variant="caption" sx={{ color: CLR.onSurfaceVar }} noWrap>
                          {user.email}
                          {user.roles?.length > 0 && ` · ${user.roles.join(', ')}`}
                        </Typography>
                      </Box>
                    </Box>
                    <Box sx={{ display: 'flex', gap: 0.5, flexShrink: 0 }}>
                      <Tooltip title="Edit user">
                        <IconButton size="small" onClick={() => setEditTarget(user)} sx={{ color: CLR.outlineVar, '&:hover': { color: CLR.primary } }}>
                          <Edit fontSize="small" />
                        </IconButton>
                      </Tooltip>
                      <Tooltip title="Delete user">
                        <IconButton size="small" onClick={() => setDeleteTarget(user)} sx={{ color: CLR.outlineVar, '&:hover': { color: 'error.main' } }}>
                          <DeleteRounded fontSize="small" />
                        </IconButton>
                      </Tooltip>
                    </Box>
                  </Box>
                  {i < arr.length - 1 && <Divider sx={{ opacity: 0.5, mx: 2.5 }} />}
                </Box>
              );
            })
          )}
        </Paper>
      </Box>

      <EditUserDialog
        user={editTarget}
        open={!!editTarget}
        onClose={() => setEditTarget(null)}
        onSaved={handleEditSaved}
      />
      <DeleteConfirmDialog
        user={deleteTarget}
        open={!!deleteTarget}
        onClose={() => !deleteLoading && setDeleteTarget(null)}
        onConfirm={handleDeleteConfirm}
        loading={deleteLoading}
      />
    </Box>
  );
}
