import { useCallback, useEffect, useState } from 'react';
import {
  Alert,
  Avatar,
  Box,
  Button,
  Chip,
  CircularProgress,
  Container,
  Dialog,
  DialogActions,
  DialogContent,
  DialogContentText,
  DialogTitle,
  FormControlLabel,
  IconButton,
  Paper,
  Skeleton,
  Switch,
  TextField,
  Tooltip,
  Typography,
} from '@mui/material';
import {
  Add,
  Close,
  Delete,
  Edit,
  LockOutlined,
  NotificationsActive,
  NotificationsNone,
  Repeat,
  Schedule,
} from '@mui/icons-material';
import AppNavbar from '../components/AppNavbar';
import { useAuth } from '../contexts/AuthContext';
import {
  createReminder,
  deleteReminder,
  getReminders,
  toggleReminder,
  updateReminder,
} from '../api/remindersApi';
import { extractErrorMessage } from '../utils/apiError';

/* ─────────────────────────────────────────
 * Helpers
 * ───────────────────────────────────────── */

const ICON_PALETTES = [
  { bg: '#E8F5E9', color: '#2E7D32' },
  { bg: '#E0F2F1', color: '#00695C' },
  { bg: '#FFFDE7', color: '#F57F17' },
  { bg: '#FFF3E0', color: '#E65100' },
  { bg: '#EDE7F6', color: '#512DA8' },
  { bg: '#FCE4EC', color: '#AD1457' },
  { bg: '#E3F2FD', color: '#1565C0' },
];

const palette = (id) => ICON_PALETTES[id % ICON_PALETTES.length];

/** "HH:mm:ss" → "HH:mm" */
const toHHmm = (timeStr) => (timeStr ? timeStr.slice(0, 5) : '');

/** "HH:mm" → "HH:mm:ss"  (API requires seconds) */
const toHHmmss = (timeStr) => (timeStr ? `${timeStr}:00` : '00:00:00');

/** DateOnly string "YYYY-MM-DD" → nice label */
const formatDate = (dateStr) => {
  if (!dateStr) return '';
  const [y, m, d] = dateStr.split('-').map(Number);
  return new Date(y, m - 1, d).toLocaleDateString('en-US', {
    month: 'short',
    day: 'numeric',
    year: 'numeric',
  });
};

/** Build a human-readable schedule label */
const scheduleLabel = (reminder) => {
  const time = toHHmm(reminder.scheduledTime);
  if (reminder.isDaily) return `Daily at ${time}`;
  if (reminder.scheduledDate) return `${formatDate(reminder.scheduledDate)} at ${time}`;
  return time;
};

/** Today's date in YYYY-MM-DD for min attribute */
const todayIso = () => new Date().toISOString().slice(0, 10);

/* ─────────────────────────────────────────
 * Skeleton
 * ───────────────────────────────────────── */
function ReminderSkeleton() {
  return (
    <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2 }}>
      {[1, 2, 3].map((i) => (
        <Paper
          key={i}
          elevation={0}
          sx={{ border: '1px solid', borderColor: 'divider', borderRadius: 3, p: 2.5 }}
        >
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
            <Skeleton variant="rounded" width={48} height={48} sx={{ borderRadius: 2.5, flexShrink: 0 }} />
            <Box sx={{ flex: 1 }}>
              <Skeleton width="50%" height={22} />
              <Skeleton width="35%" height={18} sx={{ mt: 0.5 }} />
            </Box>
            <Skeleton variant="rounded" width={44} height={26} sx={{ borderRadius: 13 }} />
          </Box>
        </Paper>
      ))}
    </Box>
  );
}

/* ─────────────────────────────────────────
 * Reminder card
 * ───────────────────────────────────────── */
function ReminderCard({ reminder, onToggle, onEdit, onDelete, toggling }) {
  const { bg, color } = palette(reminder.id);

  return (
    <Paper
      elevation={0}
      sx={{
        border: '1px solid',
        borderColor: 'divider',
        borderRadius: 3,
        p: 2.5,
        display: 'flex',
        alignItems: 'center',
        gap: 2,
        opacity: toggling ? 0.6 : 1,
        transition: 'opacity 0.2s, box-shadow 0.2s',
        '&:hover': { boxShadow: 2 },
      }}
    >
      <Avatar
        variant="rounded"
        sx={{ width: 48, height: 48, bgcolor: bg, color, borderRadius: 2.5, flexShrink: 0 }}
      >
        <NotificationsNone />
      </Avatar>

      <Box sx={{ flex: 1, minWidth: 0 }}>
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
          <Typography variant="body1" fontWeight={700} noWrap>
            {reminder.title}
          </Typography>
          {reminder.isDefault && (
            <Tooltip title="Default reminder — time is editable but it cannot be deleted">
              <LockOutlined sx={{ fontSize: 13, color: 'text.disabled', flexShrink: 0 }} />
            </Tooltip>
          )}
        </Box>

        {/* Schedule badge */}
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.75, mt: 0.5, flexWrap: 'wrap' }}>
          {reminder.isDaily ? (
            <Chip
              icon={<Repeat sx={{ fontSize: 14 }} />}
              label={scheduleLabel(reminder)}
              size="small"
              sx={{ fontSize: 11, height: 22, bgcolor: '#E8F5E9', color: '#2E7D32', fontWeight: 600 }}
            />
          ) : (
            <Chip
              icon={<Schedule sx={{ fontSize: 14 }} />}
              label={scheduleLabel(reminder)}
              size="small"
              sx={{ fontSize: 11, height: 22, bgcolor: '#F5F5F5', color: 'text.secondary', fontWeight: 600 }}
            />
          )}
          {reminder.description && (
            <Typography variant="caption" color="text.secondary" noWrap sx={{ maxWidth: 180 }}>
              {reminder.description}
            </Typography>
          )}
        </Box>
      </Box>

      <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5, flexShrink: 0 }}>
        <Tooltip title="Edit">
          <IconButton size="small" onClick={() => onEdit(reminder)} sx={{ color: 'primary.main' }}>
            <Edit fontSize="small" />
          </IconButton>
        </Tooltip>
        {!reminder.isDefault && (
          <Tooltip title="Delete">
            <IconButton size="small" onClick={() => onDelete(reminder)} sx={{ color: 'error.main' }}>
              <Delete fontSize="small" />
            </IconButton>
          </Tooltip>
        )}
        <Switch
          checked={reminder.isEnabled}
          onChange={() => onToggle(reminder.id)}
          color="primary"
          disabled={toggling}
        />
      </Box>
    </Paper>
  );
}

/* ─────────────────────────────────────────
 * Add / Edit dialog
 * ───────────────────────────────────────── */
function ReminderFormDialog({ open, onClose, onSave, initial, saving, saveError }) {
  const isEdit = Boolean(initial);
  const isDefault = Boolean(initial?.isDefault);

  const [title, setTitle] = useState('');
  const [description, setDescription] = useState('');
  const [isEnabled, setIsEnabled] = useState(true);
  const [scheduledTime, setScheduledTime] = useState('');   // "HH:mm"
  const [scheduledDate, setScheduledDate] = useState('');   // "YYYY-MM-DD"
  const [isDaily, setIsDaily] = useState(false);

  useEffect(() => {
    if (open) {
      setTitle(initial?.title ?? '');
      setDescription(initial?.description ?? '');
      setIsEnabled(initial?.isEnabled ?? true);
      setScheduledTime(toHHmm(initial?.scheduledTime ?? ''));
      setScheduledDate(initial?.scheduledDate ?? '');
      setIsDaily(initial?.isDaily ?? false);
    }
  }, [open, initial]);

  const handleSubmit = () => {
    onSave({
      title: title.trim(),
      description: description.trim(),
      isEnabled,
      scheduledTime: toHHmmss(scheduledTime),
      scheduledDate: isDaily ? null : scheduledDate || null,
      isDaily,
    });
  };

  const titleError  = title.trim().length === 0;
  const timeError   = scheduledTime === '';
  const dateError   = !isDaily && scheduledDate === '';
  const canSubmit   = !titleError && !timeError && !dateError;

  return (
    <Dialog open={open} onClose={onClose} fullWidth maxWidth="xs">
      <DialogTitle sx={{ pr: 6 }}>
        {isEdit ? 'Edit Reminder' : 'New Reminder'}
        <IconButton
          size="small"
          onClick={onClose}
          disabled={saving}
          sx={{ position: 'absolute', right: 12, top: 12 }}
        >
          <Close fontSize="small" />
        </IconButton>
      </DialogTitle>

      <DialogContent dividers>
        <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2, pt: 0.5 }}>
          {saveError && <Alert severity="error">{saveError}</Alert>}

          {isDefault && (
            <Alert severity="info" icon={<LockOutlined fontSize="small" />}>
              This is a default reminder. Only the time and enabled state can be changed.
            </Alert>
          )}

          {/* Title */}
          <TextField
            label="Title"
            size="small"
            fullWidth
            required
            value={title}
            onChange={(e) => setTitle(e.target.value)}
            error={titleError && title !== ''}
            helperText={titleError && title !== '' ? 'Title is required' : ''}
            disabled={saving || isDefault}
          />

          {/* Description */}
          <TextField
            label="Description (optional)"
            size="small"
            fullWidth
            multiline
            minRows={2}
            value={description}
            onChange={(e) => setDescription(e.target.value)}
            disabled={saving || isDefault}
          />

          {/* Time */}
          <TextField
            label="Time (24-hour)"
            type="time"
            size="small"
            fullWidth
            required
            value={scheduledTime}
            onChange={(e) => setScheduledTime(e.target.value)}
            slotProps={{ inputLabel: { shrink: true } }}
            helperText="e.g. 14:30"
            disabled={saving}
          />

          {/* Daily toggle */}
          <FormControlLabel
            control={
              <Switch
                checked={isDaily}
                onChange={(e) => {
                  setIsDaily(e.target.checked);
                  if (e.target.checked) setScheduledDate('');
                }}
                color="primary"
                disabled={saving || isDefault}
              />
            }
            label={
              <Typography variant="body2" fontWeight={500}>
                Repeat daily
              </Typography>
            }
          />

          {/* Date — hidden when isDaily */}
          {!isDaily && (
            <TextField
              label="Date"
              type="date"
              size="small"
              fullWidth
              required
              value={scheduledDate}
              onChange={(e) => setScheduledDate(e.target.value)}
              slotProps={{ inputLabel: { shrink: true }, htmlInput: { min: todayIso() } }}
              helperText="Must be today or a future date"
              disabled={saving}
            />
          )}

          {/* Enable toggle */}
          <FormControlLabel
            control={
              <Switch
                checked={isEnabled}
                onChange={(e) => setIsEnabled(e.target.checked)}
                color="primary"
                disabled={saving}
              />
            }
            label={
              <Typography variant="body2" fontWeight={500}>
                Enable reminder
              </Typography>
            }
          />
        </Box>
      </DialogContent>

      <DialogActions sx={{ px: 3, py: 2, gap: 1 }}>
        <Button onClick={onClose} disabled={saving} variant="outlined" size="small">
          Cancel
        </Button>
        <Button
          variant="contained"
          size="small"
          disabled={saving || !canSubmit}
          onClick={handleSubmit}
          sx={{ minWidth: 80 }}
        >
          {saving
            ? <CircularProgress size={16} color="inherit" />
            : isEdit ? 'Save' : 'Create'}
        </Button>
      </DialogActions>
    </Dialog>
  );
}

/* ─────────────────────────────────────────
 * Page
 * ───────────────────────────────────────── */
export default function NotificationsPage() {
  const { token } = useAuth();

  const [reminders,   setReminders]   = useState([]);
  const [loading,     setLoading]     = useState(true);
  const [fetchError,  setFetchError]  = useState(null);
  const [togglingIds, setTogglingIds] = useState({});

  const [formOpen,     setFormOpen]     = useState(false);
  const [editTarget,   setEditTarget]   = useState(null);
  const [saving,       setSaving]       = useState(false);
  const [saveError,    setSaveError]    = useState(null);

  const [deleteTarget, setDeleteTarget] = useState(null);
  const [deleting,     setDeleting]     = useState(false);

  /* ── Fetch ── */
  const fetchReminders = useCallback(async () => {
    setLoading(true);
    setFetchError(null);
    try {
      const { data } = await getReminders(token);
      setReminders(data);
    } catch (err) {
      setFetchError(extractErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, [token]);

  useEffect(() => { fetchReminders(); }, [fetchReminders]);

  /* ── Toggle ── */
  const handleToggle = async (id) => {
    setTogglingIds((p) => ({ ...p, [id]: true }));
    try {
      await toggleReminder(token, id);
      setReminders((p) => p.map((r) => (r.id === id ? { ...r, isEnabled: !r.isEnabled } : r)));
    } catch { /* silent */ } finally {
      setTogglingIds((p) => { const n = { ...p }; delete n[id]; return n; });
    }
  };

  const openAdd = () => { setEditTarget(null); setSaveError(null); setFormOpen(true); };
  const openEdit = (r) => { setEditTarget(r);  setSaveError(null); setFormOpen(true); };

  /* ── Save (create or update) ── */
  const handleSave = async (payload) => {
    setSaving(true);
    setSaveError(null);
    try {
      if (editTarget) {
        const { data } = await updateReminder(token, editTarget.id, payload);
        setReminders((p) => p.map((r) => (r.id === editTarget.id ? data : r)));
      } else {
        const { data } = await createReminder(token, payload);
        setReminders((p) => [...p, data]);
      }
      setFormOpen(false);
    } catch (err) {
      setSaveError(extractErrorMessage(err));
    } finally {
      setSaving(false);
    }
  };

  /* ── Delete ── */
  const handleDeleteConfirm = async () => {
    if (!deleteTarget) return;
    setDeleting(true);
    try {
      await deleteReminder(token, deleteTarget.id);
      setReminders((p) => p.filter((r) => r.id !== deleteTarget.id));
      setDeleteTarget(null);
    } catch {
      setDeleteTarget(null);
    } finally {
      setDeleting(false);
    }
  };

  /* ─────────────────────────────────────── */

  return (
    <Box sx={{ minHeight: '100vh', bgcolor: 'background.default' }}>
      <AppNavbar />

      <Container maxWidth="sm" sx={{ py: 4 }}>

        {/* Header */}
        <Box sx={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', mb: 4, gap: 2 }}>
          <Box>
            <Typography variant="h4" fontWeight={800} color="text.primary">
              Reminders
            </Typography>
            <Typography variant="body1" color="text.secondary" sx={{ mt: 0.5 }}>
              Curate your daily rhythm for optimal vitality.
            </Typography>
          </Box>
          <Button
            variant="contained"
            startIcon={<Add />}
            onClick={openAdd}
            sx={{ borderRadius: 2, fontWeight: 600, flexShrink: 0 }}
          >
            Add
          </Button>
        </Box>

        {/* Fetch error */}
        {fetchError && (
          <Alert severity="error" sx={{ mb: 3, borderRadius: 2 }}>{fetchError}</Alert>
        )}

        {/* Loading */}
        {loading && <ReminderSkeleton />}

        {/* Empty state */}
        {!loading && !fetchError && reminders.length === 0 && (
          <Paper elevation={0} sx={{ border: '1px solid', borderColor: 'divider', borderRadius: 3, p: 5, textAlign: 'center' }}>
            <NotificationsActive sx={{ fontSize: 52, color: 'action.disabled', mb: 1.5 }} />
            <Typography variant="body1" color="text.secondary" sx={{ mb: 2.5 }}>
              No reminders yet. Add one to get started.
            </Typography>
            <Button variant="contained" startIcon={<Add />} onClick={openAdd} sx={{ borderRadius: 2, fontWeight: 600 }}>
              Add Reminder
            </Button>
          </Paper>
        )}

        {/* Reminder list */}
        {!loading && reminders.length > 0 && (
          <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2 }}>
            {reminders.map((reminder) => (
              <ReminderCard
                key={reminder.id}
                reminder={reminder}
                onToggle={handleToggle}
                onEdit={openEdit}
                onDelete={setDeleteTarget}
                toggling={Boolean(togglingIds[reminder.id])}
              />
            ))}
          </Box>
        )}

      </Container>

      {/* Add / Edit dialog */}
      <ReminderFormDialog
        open={formOpen}
        onClose={() => { if (!saving) setFormOpen(false); }}
        onSave={handleSave}
        initial={editTarget}
        saving={saving}
        saveError={saveError}
      />

      {/* Delete confirmation */}
      <Dialog
        open={Boolean(deleteTarget)}
        onClose={() => !deleting && setDeleteTarget(null)}
        slotProps={{ paper: { sx: { borderRadius: 3 } } }}
      >
        <DialogTitle fontWeight={700}>Delete reminder?</DialogTitle>
        <DialogContent>
          <DialogContentText>
            <strong>{deleteTarget?.title}</strong> will be permanently removed.
          </DialogContentText>
        </DialogContent>
        <DialogActions sx={{ px: 3, pb: 2, gap: 1 }}>
          <Button onClick={() => setDeleteTarget(null)} disabled={deleting}>
            Cancel
          </Button>
          <Button
            variant="contained"
            color="error"
            disabled={deleting}
            onClick={handleDeleteConfirm}
            sx={{ borderRadius: 2, fontWeight: 600, minWidth: 80 }}
          >
            {deleting ? <CircularProgress size={16} color="inherit" /> : 'Delete'}
          </Button>
        </DialogActions>
      </Dialog>
    </Box>
  );
}
