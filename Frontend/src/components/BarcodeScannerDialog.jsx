import { useCallback, useRef, useState } from 'react';
import {
  Alert,
  Box,
  Button,
  CircularProgress,
  Dialog,
  DialogActions,
  DialogContent,
  DialogTitle,
  Typography,
} from '@mui/material';
import { QrCodeScanner } from '@mui/icons-material';
import { Html5Qrcode } from 'html5-qrcode';

const SCANNER_ELEMENT_ID = 'nutripulse-barcode-scanner';

export default function BarcodeScannerDialog({ open, onClose, onDetected }) {
  const [cameraError, setCameraError] = useState(null);
  const [scanning, setScanning] = useState(false);
  const scannerRef = useRef(null);
  const detectedRef = useRef(false);

  // Called by TransitionProps.onEntered — the div is guaranteed to be in the DOM here
  const startScanner = useCallback(async () => {
    setCameraError(null);
    detectedRef.current = false;

    const scanner = new Html5Qrcode(SCANNER_ELEMENT_ID);
    scannerRef.current = scanner;

    try {
      await scanner.start(
        { facingMode: 'environment' },
        { fps: 10, qrbox: { width: 240, height: 240 } },
        (decodedText) => {
          if (detectedRef.current) return;
          detectedRef.current = true;
          scanner.stop().catch(() => {}).finally(() => {
            scannerRef.current = null;
            onDetected(decodedText);
          });
        },
        () => {} // per-frame errors are expected — suppress them
      );
      setScanning(true);
    } catch (err) {
      scannerRef.current = null;
      setCameraError(
        err?.message?.toLowerCase().includes('permission')
          ? 'Camera access denied. Please allow camera access and try again.'
          : 'Could not start camera. Make sure your device has a camera.'
      );
    }
  }, [onDetected]);

  const stopScanner = useCallback(() => {
    if (scannerRef.current) {
      scannerRef.current.stop().catch(() => {});
      scannerRef.current = null;
    }
    setScanning(false);
  }, []);

  const handleClose = () => {
    stopScanner();
    setCameraError(null);
    onClose();
  };

  return (
    <Dialog
      open={open}
      onClose={handleClose}
      maxWidth="sm"
      fullWidth
      slotProps={{
        transition: {
          onEntered: startScanner, // fires after dialog animation completes — div is in DOM
          onExited: stopScanner,   // fires after close animation — clean up camera
        },
      }}
    >
      <DialogTitle sx={{ fontWeight: 700, display: 'flex', alignItems: 'center', gap: 1 }}>
        <QrCodeScanner color="primary" />
        Barcode Scanner
      </DialogTitle>

      <DialogContent sx={{ pb: 1 }}>
        {cameraError ? (
          <Alert severity="error" sx={{ borderRadius: 2 }}>
            {cameraError}
          </Alert>
        ) : (
          <>
            {!scanning && (
              <Box sx={{ display: 'flex', justifyContent: 'center', py: 4 }}>
                <CircularProgress />
              </Box>
            )}

            {/* html5-qrcode renders a <video> inside this div */}
            <Box
              id={SCANNER_ELEMENT_ID}
              sx={{
                width: '100%',
                '& video': { borderRadius: 2, width: '100% !important' },
                '& img': { display: 'none' },
              }}
            />

            {scanning && (
              <Typography
                variant="caption"
                color="text.secondary"
                sx={{ display: 'block', textAlign: 'center', mt: 1.5 }}
              >
                Point the camera at a barcode to scan
              </Typography>
            )}
          </>
        )}
      </DialogContent>

      <DialogActions sx={{ px: 3, pb: 2 }}>
        <Button onClick={handleClose} variant="outlined" sx={{ borderRadius: 2 }}>
          Cancel
        </Button>
      </DialogActions>
    </Dialog>
  );
}
