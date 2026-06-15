import { Button } from '@mui/material';
import { useNavigate } from 'react-router-dom';

export default function AuthNavButton({ to, children }) {
  const navigate = useNavigate();

  return (
    <Button
      fullWidth
      variant="outlined"
      size="large"
      onClick={() => navigate(to)}
      sx={{ borderRadius: 2, py: 1.5, fontWeight: 600, mt: 2 }}
    >
      {children}
    </Button>
  );
}
