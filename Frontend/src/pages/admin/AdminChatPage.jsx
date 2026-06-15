import { useState, useEffect, useRef, useCallback } from 'react';
import {
  Avatar,
  Box,
  CircularProgress,
  IconButton,
  TextField,
  Tooltip,
  Typography,
  useMediaQuery,
  useTheme,
} from '@mui/material';
import { ArrowBack, Send, SupportAgent } from '@mui/icons-material';
import { getConversations, getConversation, sendAdminMessage } from '../../api/adminApi';
import { CLR, avatarColor, formatTime } from './utils';

export default function AdminChatPage() {
  const theme    = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));

  const [users,        setUsers]        = useState([]);
  const [usersLoading, setUsersLoading] = useState(true);
  const [selectedUser, setSelectedUser] = useState(null);
  const [messages,     setMessages]     = useState([]);
  const [msgsLoading,  setMsgsLoading]  = useState(false);
  const [input,        setInput]        = useState('');
  const [sending,      setSending]      = useState(false);

  const messagesEndRef = useRef(null);
  const inputRef       = useRef(null);

  /* ── Load & poll conversation list (sidebar) ── */
  useEffect(() => {
    getConversations()
      .then((res) => setUsers(res.data))
      .catch(() => {})
      .finally(() => setUsersLoading(false));

    const id = setInterval(() => {
      getConversations()
        .then((res) => setUsers(res.data))
        .catch(() => {});
    }, 5000);

    return () => clearInterval(id);
  }, []);

  /* ── Load & poll messages for selected user ── */
  const fetchMessages = useCallback(async (silent = false) => {
    if (!selectedUser) return;
    if (!silent) setMsgsLoading(true);
    try {
      const { data } = await getConversation(selectedUser.userId);
      setMessages(data);
    } catch {} finally {
      if (!silent) setMsgsLoading(false);
    }
  }, [selectedUser]);

  useEffect(() => {
    if (!selectedUser) return;
    fetchMessages();
    const id = setInterval(() => fetchMessages(true), 5000);
    return () => clearInterval(id);
  }, [fetchMessages, selectedUser]);

  /* ── Auto-scroll ── */
  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages]);

  /* ── Handlers ── */
  const handleSelectUser = (user) => {
    setSelectedUser(user);
    setMessages([]);
    setInput('');
  };

  const handleSend = async () => {
    const text = input.trim();
    if (!text || sending || !selectedUser) return;
    setSending(true);
    setInput('');
    try {
      const { data } = await sendAdminMessage(selectedUser.userId, text);
      setMessages((prev) => [...prev, data]);
      setUsers((prev) =>
        prev.map((u) =>
          u.userId === selectedUser.userId
            ? { ...u, lastMessage: text, lastMessageAt: data.sentAt }
            : u
        )
      );
    } catch {
      setInput(text);
    } finally {
      setSending(false);
      inputRef.current?.focus();
    }
  };

  const handleKeyDown = (e) => {
    if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); handleSend(); }
  };

  const showList   = !isMobile || !selectedUser;
  const showThread = !isMobile || !!selectedUser;

  /* ─────────────────────────────────────── */

  return (
    <Box sx={{ display: 'flex', flex: 1, overflow: 'hidden' }}>

      {/* ── Left: user list ── */}
      {showList && (
        <Box
          sx={{
            width: { xs: '100%', md: 300 },
            flexShrink: 0,
            borderRight: { md: `1px solid ${CLR.outlineVar}26` },
            display: 'flex',
            flexDirection: 'column',
            bgcolor: CLR.surfaceLowest,
            overflow: 'hidden',
          }}
        >
          <Box sx={{ px: 2.5, py: 2, borderBottom: `1px solid ${CLR.outlineVar}26`, flexShrink: 0 }}>
            <Typography variant="subtitle2" fontWeight={800} sx={{ color: CLR.onSurface }}>
              Conversations
            </Typography>
          </Box>

          <Box sx={{ overflowY: 'auto', flex: 1 }}>
            {usersLoading ? (
              <Box sx={{ p: 4, display: 'flex', justifyContent: 'center' }}>
                <CircularProgress size={24} sx={{ color: CLR.primary }} />
              </Box>
            ) : users.length === 0 ? (
              <Box sx={{ p: 5, textAlign: 'center' }}>
                <Typography variant="body2" color="text.secondary">No users yet.</Typography>
              </Box>
            ) : (
              users.map((user) => {
                const { bg, text } = avatarColor(user.userId);
                const isActive = user.userId === selectedUser?.userId;
                return (
                  <Box
                    key={user.userId}
                    onClick={() => handleSelectUser(user)}
                    sx={{
                      display: 'flex',
                      alignItems: 'center',
                      gap: 1.5,
                      px: 2.5,
                      py: 1.75,
                      cursor: 'pointer',
                      borderRight: isActive ? `3px solid ${CLR.primary}` : '3px solid transparent',
                      bgcolor: isActive ? '#e8f5e9' : 'transparent',
                      transition: 'all 0.15s',
                      '&:hover': { bgcolor: isActive ? '#e8f5e9' : CLR.surfaceLow },
                    }}
                  >
                    <Avatar sx={{ width: 42, height: 42, bgcolor: bg, color: text, fontWeight: 700, fontSize: 13, flexShrink: 0 }}>
                      {user.userName?.slice(0, 2).toUpperCase()}
                    </Avatar>
                    <Box sx={{ flex: 1, minWidth: 0 }}>
                      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', gap: 1 }}>
                        <Typography variant="body2" fontWeight={700} noWrap sx={{ color: CLR.onSurface }}>
                          {user.userName}
                        </Typography>
                        {user.lastMessageAt && (
                          <Typography variant="caption" sx={{ color: CLR.onSurfaceVar, flexShrink: 0, fontSize: 11 }}>
                            {formatTime(user.lastMessageAt)}
                          </Typography>
                        )}
                      </Box>
                      <Typography variant="caption" sx={{ color: CLR.onSurfaceVar }} noWrap>
                        {user.lastMessage ?? <em>No messages yet</em>}
                      </Typography>
                    </Box>
                  </Box>
                );
              })
            )}
          </Box>
        </Box>
      )}

      {/* ── Right: conversation thread ── */}
      {showThread && (
        <Box sx={{ flex: 1, display: 'flex', flexDirection: 'column', overflow: 'hidden' }}>

          {!selectedUser ? (
            <Box sx={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 1.5 }}>
              <SupportAgent sx={{ fontSize: 56, color: 'action.disabled' }} />
              <Typography variant="body1" fontWeight={600} color="text.secondary">
                Select a conversation
              </Typography>
              <Typography variant="body2" color="text.disabled">
                Choose a user from the list to view their messages.
              </Typography>
            </Box>
          ) : (
            <>
              {/* Thread header */}
              <Box sx={{ px: 2.5, py: 1.5, borderBottom: `1px solid ${CLR.outlineVar}26`, bgcolor: CLR.surfaceLowest, display: 'flex', alignItems: 'center', gap: 1.5, flexShrink: 0 }}>
                {isMobile && (
                  <IconButton size="small" onClick={() => setSelectedUser(null)} sx={{ mr: 0.5 }}>
                    <ArrowBack fontSize="small" />
                  </IconButton>
                )}
                {(() => {
                  const { bg, text } = avatarColor(selectedUser.userId);
                  return (
                    <Avatar sx={{ width: 36, height: 36, bgcolor: bg, color: text, fontWeight: 700, fontSize: 13 }}>
                      {selectedUser.userName?.slice(0, 2).toUpperCase()}
                    </Avatar>
                  );
                })()}
                <Box>
                  <Typography variant="body2" fontWeight={700} sx={{ color: CLR.onSurface }}>
                    {selectedUser.userName}
                  </Typography>
                  <Typography variant="caption" sx={{ color: CLR.onSurfaceVar }}>
                    {selectedUser.email}
                  </Typography>
                </Box>
              </Box>

              {/* Messages */}
              <Box sx={{ flex: 1, overflowY: 'auto', p: 2, display: 'flex', flexDirection: 'column', gap: 1.5 }}>
                {msgsLoading ? (
                  <Box sx={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <CircularProgress size={28} sx={{ color: CLR.primary }} />
                  </Box>
                ) : messages.length === 0 ? (
                  <Box sx={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <Typography variant="body2" color="text.secondary">
                      No messages yet. Start the conversation.
                    </Typography>
                  </Box>
                ) : (
                  messages.map((msg) => {
                    const isAdmin = msg.senderIsAdmin;
                    const { bg, text } = avatarColor(selectedUser.userId);
                    return (
                      <Box
                        key={msg.id}
                        sx={{ display: 'flex', justifyContent: isAdmin ? 'flex-end' : 'flex-start', alignItems: 'flex-end', gap: 1 }}
                      >
                        {!isAdmin && (
                          <Avatar sx={{ width: 28, height: 28, bgcolor: bg, color: text, fontWeight: 700, fontSize: 11, flexShrink: 0, mb: 0.25 }}>
                            {selectedUser.userName?.slice(0, 2).toUpperCase()}
                          </Avatar>
                        )}
                        <Box sx={{ maxWidth: '70%' }}>
                          <Box sx={{
                            px: 2, py: 1.25,
                            borderRadius: isAdmin ? '18px 18px 4px 18px' : '18px 18px 18px 4px',
                            bgcolor: isAdmin ? CLR.primary : '#f0f0f0',
                            color: isAdmin ? '#fff' : CLR.onSurface,
                            wordBreak: 'break-word',
                          }}>
                            <Typography variant="body2" sx={{ lineHeight: 1.5 }}>{msg.content}</Typography>
                          </Box>
                          <Typography variant="caption" color="text.disabled" sx={{ display: 'block', mt: 0.4, textAlign: isAdmin ? 'right' : 'left', px: 0.5 }}>
                            {formatTime(msg.sentAt)}
                          </Typography>
                        </Box>
                      </Box>
                    );
                  })
                )}
                <div ref={messagesEndRef} />
              </Box>

              {/* Input */}
              <Box sx={{ px: 2.5, py: 2, borderTop: `1px solid ${CLR.outlineVar}26`, display: 'flex', gap: 1, flexShrink: 0, bgcolor: CLR.surfaceLowest }}>
                <TextField
                  inputRef={inputRef}
                  fullWidth
                  multiline
                  maxRows={4}
                  placeholder="Reply to user…"
                  value={input}
                  onChange={(e) => setInput(e.target.value)}
                  onKeyDown={handleKeyDown}
                  disabled={sending}
                  size="small"
                  sx={{ '& .MuiOutlinedInput-root': { borderRadius: 3 } }}
                />
                <Tooltip title="Send (Enter)">
                  <span>
                    <IconButton
                      onClick={handleSend}
                      disabled={!input.trim() || sending}
                      sx={{
                        bgcolor: CLR.primary,
                        color: 'white',
                        width: 40,
                        height: 40,
                        alignSelf: 'flex-end',
                        '&:hover': { bgcolor: CLR.primaryDim },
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
            </>
          )}
        </Box>
      )}
    </Box>
  );
}
