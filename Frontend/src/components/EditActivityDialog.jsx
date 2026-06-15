import { useEffect, useState } from 'react';
import {
  Box,
  Button,
  Dialog,
  DialogActions,
  DialogContent,
  IconButton,
  Slider,
  TextField,
  Typography,
} from '@mui/material';
import {
  Bedtime,
  BoltOutlined,
  KeyboardArrowDown,
  KeyboardArrowUp,
} from '@mui/icons-material';

/* ─── helpers ─────────────────────────────────────────────────────────────── */

function decimalToHM(decimal) {
  const h = Math.floor(decimal);
  const m = Math.round((decimal - h) * 60);
  return { h, m };
}

function hmToDecimal(h, m) {
  return h + m / 60;
}

function formatSleep(h, m) {
  if (h === 0) return `${m}m`;
  if (m === 0) return `${h}h`;
  return `${h}h ${m}m`;
}

/* ─── Sleep picker ─────────────────────────────────────────────────────────── */

function SpinnerBox({ value, label, onUp, onDown, format }) {
  return (
    <Box sx={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 0.5 }}>
      <IconButton onClick={onUp} size="large" sx={{ color: 'inherit' }}>
        <KeyboardArrowUp fontSize="large" />
      </IconButton>

      <Typography variant="h2" fontWeight={800} sx={{ lineHeight: 1, minWidth: 80, textAlign: 'center' }}>
        {format ? format(value) : value}
      </Typography>

      <IconButton onClick={onDown} size="large" sx={{ color: 'inherit' }}>
        <KeyboardArrowDown fontSize="large" />
      </IconButton>

      <Typography variant="caption" fontWeight={700} sx={{ letterSpacing: 1.5, opacity: 0.65, textTransform: 'uppercase' }}>
        {label}
      </Typography>
    </Box>
  );
}

function SleepPicker({ hours, minutes, onHours, onMinutes }) {
  return (
    <Box sx={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 2, py: 1 }}>
      <SpinnerBox
        value={hours}
        label="Hours"
        onUp={() => onHours(Math.min(hours + 1, 23))}
        onDown={() => onHours(Math.max(hours - 1, 0))}
        format={(v) => String(v).padStart(2, '0')}
      />

      <Typography variant="h2" fontWeight={300} sx={{ pb: 5, opacity: 0.5 }}>:</Typography>

      <SpinnerBox
        value={minutes}
        label="Minutes"
        onUp={() => onMinutes((minutes + 5) % 60)}
        onDown={() => onMinutes((minutes - 5 + 60) % 60)}
        format={(v) => String(v).padStart(2, '0')}
      />
    </Box>
  );
}

/* ─── Steps picker ─────────────────────────────────────────────────────────── */

function StepsPicker({ steps, onChange }) {
  return (
    <Box sx={{ px: 1, py: 1 }}>
      <Typography variant="h2" fontWeight={800} sx={{ textAlign: 'center', letterSpacing: -1, mb: 3 }}>
        {steps.toLocaleString()}
      </Typography>

      <Slider
        value={Math.min(steps, 30000)}
        min={0}
        max={30000}
        step={100}
        onChange={(_, v) => onChange(v)}
        sx={{
          color: '#9F1239',
          '& .MuiSlider-thumb': { width: 20, height: 20 },
          '& .MuiSlider-rail':  { opacity: 0.25 },
        }}
      />

      <Box sx={{ display: 'flex', justifyContent: 'space-between', mt: -0.5, mb: 3 }}>
        <Typography variant="caption" color="text.disabled">0</Typography>
        <Typography variant="caption" color="text.disabled">30,000</Typography>
      </Box>

      <TextField
        label="Exact step count"
        type="number"
        value={steps}
        onChange={(e) => {
          const v = Math.max(0, Math.min(100000, Number(e.target.value) || 0));
          onChange(v);
        }}
        fullWidth
        size="small"
        slotProps={{ htmlInput: { min: 0, max: 100000 } }}
      />
    </Box>
  );
}

/* ─── Config per type ─────────────────────────────────────────────────────── */

const CONFIG = {
  sleep: {
    label:   'Sleep Quality',
    icon:    <Bedtime sx={{ fontSize: 36 }} />,
    bgcolor: '#FEFCE8',
    color:   '#78350F',
  },
  steps: {
    label:   'Steps Today',
    icon:    <BoltOutlined sx={{ fontSize: 36 }} />,
    bgcolor: '#FFF1F2',
    color:   '#9F1239',
  },
};

/* ─── Main dialog ─────────────────────────────────────────────────────────── */

export default function EditActivityDialog({ open, type, currentValue, onClose, onSave }) {
  const [hours,   setHours]   = useState(0);
  const [minutes, setMinutes] = useState(0);
  const [steps,   setSteps]   = useState(0);
  const [saving,  setSaving]  = useState(false);

  useEffect(() => {
    if (!open) return;
    if (type === 'sleep') {
      const { h, m } = decimalToHM(currentValue ?? 0);
      setHours(h);
      setMinutes(m);
    } else {
      setSteps(currentValue ?? 0);
    }
  }, [open, type, currentValue]);

  const handleSave = async () => {
    setSaving(true);
    try {
      const value = type === 'sleep' ? hmToDecimal(hours, minutes) : steps;
      await onSave(value);
      onClose();
    } finally {
      setSaving(false);
    }
  };

  const cfg = CONFIG[type] ?? CONFIG.sleep;

  const previewLabel =
    type === 'sleep'
      ? formatSleep(hours, minutes)
      : `${steps.toLocaleString()} steps`;

  return (
    <Dialog
      open={open}
      onClose={onClose}
      maxWidth="xs"
      fullWidth
      slotProps={{ paper: { sx: { borderRadius: 4, overflow: 'hidden' } } }}
    >
      {/* Colored header */}
      <Box
        sx={{
          bgcolor: cfg.bgcolor,
          px: 3,
          pt: 4,
          pb: 3,
          textAlign: 'center',
          color: cfg.color,
        }}
      >
        <Box sx={{ mb: 1, opacity: 0.85 }}>{cfg.icon}</Box>
        <Typography variant="h6" fontWeight={700}>
          {cfg.label}
        </Typography>
        <Typography variant="body2" sx={{ opacity: 0.6, mt: 0.25 }}>
          {previewLabel}
        </Typography>
      </Box>

      <DialogContent sx={{ pt: 3, pb: 1 }}>
        {type === 'sleep' ? (
          <SleepPicker
            hours={hours}
            minutes={minutes}
            onHours={setHours}
            onMinutes={setMinutes}
          />
        ) : (
          <StepsPicker steps={steps} onChange={setSteps} />
        )}
      </DialogContent>

      <DialogActions sx={{ px: 3, pb: 3, gap: 1 }}>
        <Button onClick={onClose} disabled={saving} sx={{ borderRadius: 2 }}>
          Cancel
        </Button>
        <Button
          variant="contained"
          onClick={handleSave}
          loading={saving}
          sx={{
            borderRadius: 2,
            fontWeight: 700,
            bgcolor: cfg.color,
            '&:hover': { bgcolor: cfg.color, filter: 'brightness(0.9)' },
          }}
        >
          Save
        </Button>
      </DialogActions>
    </Dialog>
  );
}
