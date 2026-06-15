import { Box, Container, Paper, Typography } from '@mui/material';

export default function AuthCard({ children }) {
  return (
    <Box
      sx={{
        minHeight: '100vh',
        display: 'flex',
        alignItems: 'center',
        background: 'linear-gradient(135deg, #e8f5e9 0%, #f3e5f5 100%)',
        py: 4,
      }}
    >
      <Container maxWidth="xs">
        <Paper
          elevation={0}
          sx={{
            p: { xs: 3, sm: 5 },
            borderRadius: 4,
            border: '1px solid',
            borderColor: 'divider',
          }}
        >
          <Box sx={{ textAlign: 'center', mb: 4 }}>
            <Typography
              variant="h4"
              fontWeight={700}
              sx={{ color: 'primary.main', letterSpacing: -0.5 }}
            >
              NutriPulse
            </Typography>
            <Typography variant="body2" color="text.secondary" sx={{ mt: 0.5 }}>
              Track your nutrition. Feel the difference.
            </Typography>
          </Box>

          {children}
        </Paper>
      </Container>
    </Box>
  );
}
