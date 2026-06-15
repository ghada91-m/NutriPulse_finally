import { Box, Paper, Typography } from '@mui/material';

export default function ActivityCard({ icon, value, label, bgcolor, color, onClick }) {
  return (
    <Paper
      elevation={0}
      onClick={onClick}
      sx={{
        p: 3,
        borderRadius: 4,
        bgcolor,
        border: 'none',
        cursor: 'pointer',
        userSelect: 'none',
        transition: 'transform 0.15s ease, filter 0.15s ease',
        '&:hover':  { transform: 'translateY(-2px)', filter: 'brightness(0.97)' },
        '&:active': { transform: 'translateY(0)',    filter: 'brightness(0.93)' },
      }}
    >
      <Box sx={{ color, mb: 2.5, opacity: 0.85 }}>{icon}</Box>

      <Typography
        variant="h4"
        fontWeight={800}
        sx={{ color, lineHeight: 1, letterSpacing: -0.5, mb: 0.75 }}
      >
        {value}
      </Typography>

      <Typography
        variant="caption"
        fontWeight={700}
        sx={{ color, opacity: 0.6, letterSpacing: 1.2, textTransform: 'uppercase' }}
      >
        {label}
      </Typography>
    </Paper>
  );
}
