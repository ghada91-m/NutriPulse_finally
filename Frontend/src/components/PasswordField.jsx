import { useState } from 'react';
import { IconButton, InputAdornment, TextField } from '@mui/material';
import { Visibility, VisibilityOff } from '@mui/icons-material';

export default function PasswordField({ name, label, value, onChange, autoComplete, error, helperText, sx }) {
  const [show, setShow] = useState(false);

  return (
    <TextField
      name={name}
      label={label}
      type={show ? 'text' : 'password'}
      value={value}
      onChange={onChange}
      fullWidth
      required
      autoComplete={autoComplete}
      error={error}
      helperText={helperText}
      sx={sx}
      slotProps={{
        input: {
          endAdornment: (
            <InputAdornment position="end">
              <IconButton
                onClick={() => setShow((prev) => !prev)}
                edge="end"
                aria-label={show ? 'Hide password' : 'Show password'}
              >
                {show ? <VisibilityOff /> : <Visibility />}
              </IconButton>
            </InputAdornment>
          ),
        },
      }}
    />
  );
}
