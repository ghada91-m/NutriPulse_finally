import { useCallback, useEffect, useRef, useState } from 'react';
import {
  Alert,
  Avatar,
  Box,
  CircularProgress,
  Container,
  IconButton,
  Paper,
  Skeleton,
  TextField,
  Tooltip,
  Typography,
} from '@mui/material';
import { Send, SupportAgent } from '@mui/icons-material';
import AppNavbar from '../components/AppNavbar';
import { useAuth } from '../contexts/AuthContext';
import { getChatMessages, sendChatMessage } from '../api/chatApi';
import { extractErrorMessage } from '../utils/apiError';

const POLL_INTERVAL_MS = 5000;

/* ─────────────────────────────────────────
 * Helpers
 * ───────────────────────────────────────── */
function formatTime(isoString) {
  const date = new Date(isoString);
  const now = new Date();
  const isToday =
    date.getDate() === now.getDate() &&
    date.getMonth() === now.getMonth() &&
    date.getFullYear() === now.getFullYear();

  const yesterday = new Date(now);
  yesterday.setDate(now.getDate() - 1);
  const isYesterday =
    date.getDate() === yesterday.getDate() &&
    date.getMonth() === yesterday.getMonth() &&
    date.getFullYear() === yesterday.getFullYear();

  const time = date.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit', hour12: true });

  if (isToday) return time;
  if (isYesterday) return `Yesterday ${time}`;
  return `${date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' })} ${time}`;
}

/* ─────────────────────────────────────────
 * Loading skeleton
 * ───────────────────────────────────────── */
function MessagesSkeleton() {
  return (
    <Box sx={{ display: 'flex', flexDirection: 'column', gap: 1.5, p: 2 }}>
      {[false, true, false, true, false].map((isRight, i) => (
        <Box
          key={i}
          sx={{ display: 'flex', justifyContent: isRight ? 'flex-end' : 'flex-start' }}
        >
          <Skeleton
            variant="rounded"
            width={isRight ? 180 : 220}
            height={40}
            sx={{ borderRadius: 3 }}
          />
        </Box>
      ))}
    </Box>
  );
}

/* ─────────────────────────────────────────
 * Single message bubble
 * ───────────────────────────────────────── */
function MessageBubble({ message }) {
  const isUser = !message.senderIsAdmin;

  return (
    <Box
      sx={{
        display: 'flex',
        justifyContent: isUser ? 'flex-end' : 'flex-start',
        alignItems: 'flex-end',
        gap: 1,
      }}
    >
      {/* Admin avatar */}
      {!isUser && (
        <Avatar
          sx={{
            width: 30,
            height: 30,
            bgcolor: 'primary.main',
            flexShrink: 0,
            mb: 0.25,
          }}
        >
          <SupportAgent sx={{ fontSize: 16 }} />
        </Avatar>
      )}

      <Box sx={{ maxWidth: '72%' }}>
        <Box
          sx={{
            px: 2,
            py: 1.25,
            borderRadius: isUser ? '18px 18px 4px 18px' : '18px 18px 18px 4px',
            bgcolor: isUser ? 'primary.main' : 'grey.100',
            color: isUser ? 'primary.contrastText' : 'text.primary',
            wordBreak: 'break-word',
          }}
        >
          <Typography variant="body2" sx={{ lineHeight: 1.5 }}>
            {message.content}
          </Typography>
        </Box>
        <Typography
          variant="caption"
          color="text.disabled"
          sx={{ display: 'block', mt: 0.4, textAlign: isUser ? 'right' : 'left', px: 0.5 }}
        >
          {formatTime(message.sentAt)}
        </Typography>
      </Box>
    </Box>
  );
}

/* ─────────────────────────────────────────
 * Page
 * ───────────────────────────────────────── */
export default function ChatPage() {
  const { token } = useAuth();

  const [messages, setMessages]     = useState([]);
  const [loading, setLoading]       = useState(true);
  const [fetchError, setFetchError] = useState(null);

  const [input, setInput]     = useState('');
  const [sending, setSending] = useState(false);
  const [sendError, setSendError] = useState(null);

  const messagesEndRef = useRef(null);
  const inputRef       = useRef(null);

  const scrollToBottom = () =>
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });

  /* ── Fetch ── */
  const fetchMessages = useCallback(async (silent = false) => {
    if (!silent) setLoading(true);
    try {
      const { data } = await getChatMessages(token);
      setMessages(data);
      setFetchError(null);
    } catch (err) {
      if (!silent) setFetchError(extractErrorMessage(err));
    } finally {
      if (!silent) setLoading(false);
    }
  }, [token]);

  /* Initial load + polling */
  useEffect(() => {
    fetchMessages();
    const id = setInterval(() => fetchMessages(true), POLL_INTERVAL_MS);
    return () => clearInterval(id);
  }, [fetchMessages]);

  /* Scroll to bottom on new messages */
  useEffect(() => { scrollToBottom(); }, [messages]);

  /* ── Send ── */
  const handleSend = async () => {
    const text = input.trim();
    if (!text || sending) return;

    setSending(true);
    setSendError(null);
    setInput('');

    try {
      const { data: newMsg } = await sendChatMessage(token, text);
      setMessages((prev) => [...prev, newMsg]);
    } catch (err) {
      setSendError(extractErrorMessage(err));
      setInput(text); // restore input on failure
    } finally {
      setSending(false);
      inputRef.current?.focus();
    }
  };

  const handleKeyDown = (e) => {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault();
      handleSend();
    }
  };

  /* ─────────────────────────────────────── */

  return (
    <Box sx={{ height: '100vh', display: 'flex', flexDirection: 'column', bgcolor: 'background.default' }}>
      <AppNavbar />

      <Box sx={{ flex: 1, overflow: 'hidden', display: 'flex', flexDirection: 'column' }}>
        <Container
          maxWidth="sm"
          sx={{ flex: 1, overflow: 'hidden', display: 'flex', flexDirection: 'column', py: 3 }}
        >
          {/* Header */}
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1.5, mb: 2, flexShrink: 0 }}>
            <Avatar sx={{ bgcolor: 'primary.main', width: 40, height: 40 }}>
              <SupportAgent />
            </Avatar>
            <Box>
              <Typography variant="h6" fontWeight={700} sx={{ lineHeight: 1.2 }}>
                Support
              </Typography>
              <Typography variant="caption" color="text.secondary">
                NutriPulse Admin
              </Typography>
            </Box>
          </Box>

          {/* Messages area */}
          <Paper
            elevation={0}
            sx={{
              flex: 1,
              overflow: 'auto',
              border: '1px solid',
              borderColor: 'divider',
              borderRadius: 3,
              mb: 2,
              display: 'flex',
              flexDirection: 'column',
            }}
          >
            {/* Fetch error */}
            {fetchError && (
              <Alert severity="error" sx={{ m: 2, borderRadius: 2 }}>
                {fetchError}
              </Alert>
            )}

            {/* Loading skeleton */}
            {loading && <MessagesSkeleton />}

            {/* Empty state */}
            {!loading && !fetchError && messages.length === 0 && (
              <Box
                sx={{
                  flex: 1,
                  display: 'flex',
                  flexDirection: 'column',
                  alignItems: 'center',
                  justifyContent: 'center',
                  p: 4,
                  gap: 1,
                }}
              >
                <SupportAgent sx={{ fontSize: 52, color: 'action.disabled' }} />
                <Typography variant="body1" fontWeight={600} color="text.secondary">
                  No messages yet
                </Typography>
                <Typography variant="body2" color="text.disabled" sx={{ textAlign: 'center' }}>
                  Send a message below and our admin will get back to you.
                </Typography>
              </Box>
            )}

            {/* Message list */}
            {!loading && messages.length > 0 && (
              <Box sx={{ p: 2, display: 'flex', flexDirection: 'column', gap: 1.5 }}>
                {messages.map((msg) => (
                  <MessageBubble key={msg.id} message={msg} />
                ))}
                <div ref={messagesEndRef} />
              </Box>
            )}
          </Paper>

          {/* Send error */}
          {sendError && (
            <Alert severity="error" sx={{ mb: 1.5, borderRadius: 2 }}>
              {sendError}
            </Alert>
          )}

          {/* Input row */}
          <Box sx={{ display: 'flex', gap: 1, flexShrink: 0 }}>
            <TextField
              inputRef={inputRef}
              fullWidth
              multiline
              maxRows={4}
              placeholder="Type a message…"
              value={input}
              onChange={(e) => setInput(e.target.value)}
              onKeyDown={handleKeyDown}
              disabled={sending}
              size="small"
              sx={{
                '& .MuiOutlinedInput-root': { borderRadius: 3 },
              }}
            />
            <Tooltip title="Send (Enter)">
              <span>
                <IconButton
                  color="primary"
                  onClick={handleSend}
                  disabled={!input.trim() || sending}
                  sx={{
                    bgcolor: 'primary.main',
                    color: 'white',
                    width: 40,
                    height: 40,
                    alignSelf: 'flex-end',
                    '&:hover': { bgcolor: 'primary.dark' },
                    '&.Mui-disabled': { bgcolor: 'action.disabledBackground', color: 'action.disabled' },
                  }}
                >
                  {sending
                    ? <CircularProgress size={18} color="inherit" />
                    : <Send fontSize="small" />}
                </IconButton>
              </span>
            </Tooltip>
          </Box>
        </Container>
      </Box>
    </Box>
  );
}
