import { Button, CircularProgress } from '@mui/material';

export default function SubmitButton({ loading, disabled, children }) {
  return (
    <Button
      type="submit"
      fullWidth
      variant="contained"
      size="large"
      disabled={loading || disabled}
      sx={{ borderRadius: 2, py: 1.5, fontWeight: 600 }}
    >
      {loading ? <CircularProgress size={22} color="inherit" /> : children}
    </Button>
  );
}
