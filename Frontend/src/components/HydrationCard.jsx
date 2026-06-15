import { useEffect, useRef, useState } from 'react';
import { Box, IconButton, Paper, Typography } from '@mui/material';
import { Add, LocalDrink, Remove } from '@mui/icons-material';

const TARGET_L = 2.5;
const CUP_AMOUNT_L = 0.25;
const TOTAL_CUPS = Math.round(TARGET_L / CUP_AMOUNT_L); // 10 cups = 2.5 L

export default function HydrationCard({ initialCups = 0, onSave }) {
  const [cups, setCups] = useState(initialCups);
  const saveTimer = useRef(null);

  // Sync when the parent finishes loading the initial value from the backend
  useEffect(() => {
    setCups(initialCups);
  }, [initialCups]);

  const scheduleSave = (next) => {
    clearTimeout(saveTimer.current);
    saveTimer.current = setTimeout(() => onSave?.(next), 700);
  };

  const increment = () => {
    if (cups >= TOTAL_CUPS) return;
    const next = cups + 1;
    setCups(next);
    scheduleSave(next);
  };

  const decrement = () => {
    if (cups <= 0) return;
    const next = cups - 1;
    setCups(next);
    scheduleSave(next);
  };

  const currentL = cups * CUP_AMOUNT_L;

  return (
    <Paper elevation={0} sx={{ p: 3, borderRadius: 3, border: '1px solid', borderColor: 'divider' }}>
      <Box sx={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', mb: 2 }}>
        <Box>
          <Typography variant="subtitle1" fontWeight={600}>
            Hydration
          </Typography>
          <Typography variant="body2" color="text.secondary">
            Target: {TARGET_L} Liters
          </Typography>
        </Box>
        <Typography variant="h5" fontWeight={700} color="success.main">
          {currentL.toFixed(1)}
          <Typography component="span" variant="body2" color="text.secondary" sx={{ ml: 0.5 }}>
            L
          </Typography>
        </Typography>
      </Box>

      <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.75, flexWrap: 'wrap' }}>
        {Array.from({ length: TOTAL_CUPS }).map((_, i) => (
          <LocalDrink
            key={i}
            sx={{
              fontSize: 26,
              color: i < cups ? 'success.main' : 'action.disabled',
              transition: 'color 0.2s',
            }}
          />
        ))}

        <Box sx={{ display: 'flex', gap: 0.5, ml: 1 }}>
          <IconButton
            size="small"
            onClick={decrement}
            disabled={cups === 0}
            sx={{ border: '1px solid', borderColor: 'divider', bgcolor: 'background.paper' }}
          >
            <Remove fontSize="small" />
          </IconButton>
          <IconButton
            size="small"
            onClick={increment}
            disabled={cups >= TOTAL_CUPS}
            sx={{ border: '1px solid', borderColor: 'divider', bgcolor: 'background.paper' }}
          >
            <Add fontSize="small" />
          </IconButton>
        </Box>
      </Box>

      <Typography variant="caption" color="text.secondary" sx={{ display: 'block', mt: 1.5 }}>
        {cups} / {TOTAL_CUPS} cups &mdash; each cup is {CUP_AMOUNT_L * 1000} ml
      </Typography>
    </Paper>
  );
}
