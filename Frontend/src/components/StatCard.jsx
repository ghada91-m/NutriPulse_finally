import { Box, LinearProgress, Paper, Typography } from '@mui/material';

export default function StatCard({ icon, label, current, goal, unit, color }) {
  const progress = goal > 0 ? Math.min((current / goal) * 100, 100) : 0;
  const remaining = Math.max(goal - current, 0);

  return (
    <Paper
      elevation={0}
      sx={{
        p: 3,
        borderRadius: 3,
        border: '1px solid',
        borderColor: 'divider',
        height: '100%',
      }}
    >
      <Box sx={{ display: 'flex', alignItems: 'center', gap: 1.5, mb: 2 }}>
        <Box
          sx={{
            width: 40,
            height: 40,
            borderRadius: 2,
            bgcolor: `${color}.50`,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            color: `${color}.main`,
          }}
        >
          {icon}
        </Box>
        <Typography variant="body2" color="text.secondary" fontWeight={500}>
          {label}
        </Typography>
      </Box>

      <Typography variant="h4" fontWeight={700} color="text.primary" sx={{ lineHeight: 1 }}>
        {current.toLocaleString()}
        <Typography component="span" variant="body2" color="text.secondary" sx={{ ml: 0.5 }}>
          {unit}
        </Typography>
      </Typography>

      <Typography variant="caption" color="text.secondary" sx={{ display: 'block', mt: 0.5, mb: 1.5 }}>
        {remaining.toLocaleString()} {unit} remaining of {goal.toLocaleString()} {unit}
      </Typography>

      <LinearProgress
        variant="determinate"
        value={progress}
        sx={{
          height: 6,
          borderRadius: 3,
          bgcolor: `${color}.100`,
          '& .MuiLinearProgress-bar': { bgcolor: `${color}.main`, borderRadius: 3 },
        }}
      />
    </Paper>
  );
}
