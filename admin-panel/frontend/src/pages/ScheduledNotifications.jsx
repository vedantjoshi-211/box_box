import { useEffect, useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import {
  CalendarClock,
  RefreshCw,
  Plus,
  Edit2,
  Trash2,
  Pause,
  Play,
  Send,
  Search,
  Clock,
  CheckCircle,
  XCircle,
  Loader2,
  Copy,
  ChevronDown,
  ChevronRight,
  X,
} from 'lucide-react';
import { scheduledNotificationsApi } from '../services/api';
import ImageUploader from '../components/ImageUploader';
import NavigationPicker from '../components/NavigationPicker';
import Pagination from '../components/Pagination';
import toast from 'react-hot-toast';

const STATUS_TABS = [
  { key: 'pending', label: 'Pending' },
  { key: 'all', label: 'All' },
  { key: 'paused', label: 'Paused' },
  { key: 'sent', label: 'Sent' },
  { key: 'failed', label: 'Failed' },
  { key: 'skipped', label: 'Skipped' },
];

const toLocalDatetimeInput = (isoString) => {
  if (!isoString) return '';
  const d = new Date(isoString);
  if (Number.isNaN(d.getTime())) return '';
  const pad = (n) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(d.getHours())}:${pad(d.getMinutes())}`;
};

const formatCountdown = (isoString, nowMs) => {
  if (!isoString) return '';
  const diff = new Date(isoString).getTime() - nowMs;
  if (diff <= 0) {
    const minsAgo = Math.round(Math.abs(diff) / 60000);
    return minsAgo < 1 ? 'Due now' : `${minsAgo}m ago`;
  }
  const totalMins = Math.floor(diff / 60000);
  const days = Math.floor(totalMins / (60 * 24));
  const hours = Math.floor((totalMins % (60 * 24)) / 60);
  const mins = totalMins % 60;
  if (days > 0) return `in ${days}d ${hours}h`;
  if (hours > 0) return `in ${hours}h ${mins}m`;
  return `in ${mins}m`;
};

const getSessionBadge = (item) => {
  if (item.source === 'manual') {
    return { label: 'MANUAL', className: 'bg-f1-teal/10 text-f1-teal border border-f1-teal/30' };
  }
  const s = String(item.sessionName || '').toLowerCase();
  if (s === 'race') {
    return { label: 'RACE', className: 'badge-red' };
  }
  if (s.includes('sprint')) {
    return { label: s.includes('qual') ? 'SPRINT QUALI' : 'SPRINT', className: 'bg-purple-500/15 text-purple-300 border border-purple-500/30' };
  }
  if (s === 'qualifying') {
    return { label: 'QUALI', className: 'badge-gold' };
  }
  return { label: item.sessionName?.toUpperCase() || 'PRACTICE', className: 'badge-grey' };
};

const statusBadgeClass = (status) => {
  if (status === 'pending') return 'bg-f1-gold/10 text-f1-gold border border-f1-gold/30';
  if (status === 'sent') return 'badge-teal';
  if (status === 'failed') return 'badge-red';
  if (status === 'paused') return 'bg-purple-500/10 text-purple-300 border border-purple-500/30';
  return 'badge-grey';
};

const emptyForm = () => {
  const inOneHour = new Date(Date.now() + 60 * 60 * 1000);
  return {
    title: '',
    body: '',
    imageUrl: '',
    imagePublicId: '',
    navigationRoute: '/schedule',
    scheduledForLocal: toLocalDatetimeInput(inOneHour.toISOString()),
    leadMinutes: 10,
    status: 'pending',
    sessionStartUtc: null,
    source: 'manual',
  };
};

const ScheduledNotifications = () => {
  const queryClient = useQueryClient();
  const [statusFilter, setStatusFilter] = useState('pending');
  const [search, setSearch] = useState('');
  const [debouncedSearch, setDebouncedSearch] = useState('');
  const [page, setPage] = useState(1);
  const [nowMs, setNowMs] = useState(() => Date.now());

  // Modals
  const [editModalOpen, setEditModalOpen] = useState(false);
  const [editingItem, setEditingItem] = useState(null);
  const [form, setForm] = useState(emptyForm);
  const [showImage, setShowImage] = useState(false);

  const [syncModalOpen, setSyncModalOpen] = useState(false);
  const [syncYear, setSyncYear] = useState(() => {
    const d = new Date();
    return d.getUTCMonth() === 11 && d.getUTCDate() >= 14
      ? d.getUTCFullYear() + 1
      : d.getUTCFullYear();
  });
  const [syncLeadMinutes, setSyncLeadMinutes] = useState(10);

  const [confirmDelete, setConfirmDelete] = useState(null);
  const [confirmSendNow, setConfirmSendNow] = useState(null);
  const [showSetupGuide, setShowSetupGuide] = useState(false);

  useEffect(() => {
    const timer = setInterval(() => setNowMs(Date.now()), 30000);
    return () => clearInterval(timer);
  }, []);

  useEffect(() => {
    const t = setTimeout(() => {
      setDebouncedSearch(search.trim());
      setPage(1);
    }, 300);
    return () => clearTimeout(t);
  }, [search]);

  const { data, isLoading } = useQuery({
    queryKey: ['scheduledNotifications', statusFilter, debouncedSearch, page],
    queryFn: () =>
      scheduledNotificationsApi
        .list({
          status: statusFilter,
          search: debouncedSearch || undefined,
          page,
          limit: 50,
        })
        .then((r) => r.data),
  });

  const invalidateAll = () => {
    queryClient.invalidateQueries(['scheduledNotifications']);
    queryClient.invalidateQueries(['notifications']);
    queryClient.invalidateQueries(['notifStats']);
    queryClient.invalidateQueries(['recentNotifs']);
  };

  const syncMutation = useMutation({
    mutationFn: (payload) => scheduledNotificationsApi.sync(payload),
    onSuccess: (res) => {
      const { created, updated, skipped, year } = res.data;
      toast.success(`Synced ${year}: +${created} created, ${updated} updated, ${skipped} unchanged`);
      setSyncModalOpen(false);
      setStatusFilter('pending');
      setPage(1);
      invalidateAll();
    },
    onError: (e) => toast.error(e.response?.data?.error || 'Schedule sync failed'),
  });

  const saveMutation = useMutation({
    mutationFn: ({ id, payload }) =>
      id ? scheduledNotificationsApi.update(id, payload) : scheduledNotificationsApi.create(payload),
    onSuccess: (_, vars) => {
      toast.success(vars.id ? 'Scheduled notification updated!' : 'Notification scheduled!');
      setEditModalOpen(false);
      setEditingItem(null);
      invalidateAll();
    },
    onError: (e) => toast.error(e.response?.data?.error || 'Save failed'),
  });

  const toggleStatusMutation = useMutation({
    mutationFn: ({ id, status }) => scheduledNotificationsApi.update(id, { status }),
    onSuccess: (_, vars) => {
      toast.success(vars.status === 'paused' ? 'Alert paused' : 'Alert resumed');
      invalidateAll();
    },
    onError: (e) => toast.error(e.response?.data?.error || 'Status update failed'),
  });

  const sendNowMutation = useMutation({
    mutationFn: (id) => scheduledNotificationsApi.sendNow(id),
    onSuccess: () => {
      toast.success('Notification sent to all users!');
      setConfirmSendNow(null);
      invalidateAll();
    },
    onError: (e) => {
      toast.error(e.response?.data?.error || 'Send failed');
      setConfirmSendNow(null);
      invalidateAll();
    },
  });

  const deleteMutation = useMutation({
    mutationFn: (id) => scheduledNotificationsApi.delete(id),
    onSuccess: () => {
      toast.success('Scheduled notification deleted');
      setConfirmDelete(null);
      invalidateAll();
    },
    onError: (e) => toast.error(e.response?.data?.error || 'Delete failed'),
  });

  const openCreateModal = () => {
    setEditingItem(null);
    setForm(emptyForm());
    setShowImage(false);
    setEditModalOpen(true);
  };

  const openEditModal = (item) => {
    setEditingItem(item);
    setForm({
      title: item.title || '',
      body: item.body || '',
      imageUrl: item.imageUrl || '',
      imagePublicId: '',
      navigationRoute: item.navigationRoute || '/schedule',
      scheduledForLocal: toLocalDatetimeInput(item.scheduledFor),
      leadMinutes: item.leadMinutes ?? 10,
      status: item.status === 'paused' ? 'paused' : 'pending',
      sessionStartUtc: item.sessionStartUtc || null,
      source: item.source || 'manual',
    });
    setShowImage(Boolean(item.imageUrl));
    setEditModalOpen(true);
  };

  const applyLeadMinutes = (minutes) => {
    const lm = Math.max(0, Math.min(1440, Number(minutes) || 0));
    setForm((prev) => {
      if (!prev.sessionStartUtc) return { ...prev, leadMinutes: lm };
      const shifted = new Date(new Date(prev.sessionStartUtc).getTime() - lm * 60 * 1000);
      return {
        ...prev,
        leadMinutes: lm,
        scheduledForLocal: toLocalDatetimeInput(shifted.toISOString()),
      };
    });
  };

  const handleSave = (e) => {
    e.preventDefault();
    if (!form.title.trim()) return toast.error('Title is required');
    if (!form.body.trim()) return toast.error('Body is required');
    if (!form.scheduledForLocal) return toast.error('Scheduled date & time is required');

    const localDate = new Date(form.scheduledForLocal);
    if (Number.isNaN(localDate.getTime())) return toast.error('Invalid date/time');

    const payload = {
      title: form.title.trim(),
      body: form.body.trim(),
      imageUrl: form.imageUrl || null,
      navigationRoute: form.navigationRoute,
      scheduledFor: localDate.toISOString(),
      status: form.status,
    };
    if (editingItem && editingItem.sessionStartUtc) {
      payload.leadMinutes = Number.isFinite(Number(form.leadMinutes)) ? Number(form.leadMinutes) : 10;
    }

    saveMutation.mutate({ id: editingItem?._id, payload });
  };

  const cronEndpoint = `${(import.meta.env.VITE_API_URL || 'https://f1hub-2vbq.onrender.com').replace(/\/+$/, '')}/api/scheduled-notifications/process`;

  const copyText = (text) => {
    navigator.clipboard.writeText(text);
    toast.success('Copied!');
  };

  const stats = data?.stats || {};
  const nextAlert = data?.nextAlert;
  const items = data?.items || [];

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="page-header">
        <div>
          <h1 className="page-title">Scheduled Notifications</h1>
          <p className="page-subtitle">
            Auto-alerts 10 min before every Practice, Qualifying, Sprint &amp; Race + custom schedules
          </p>
        </div>
        <div className="flex flex-wrap items-center gap-2">
          <button
            onClick={() => setSyncModalOpen(true)}
            className="btn-secondary text-sm"
          >
            <RefreshCw size={15} />
            Sync OpenF1
          </button>
          <button
            onClick={openCreateModal}
            className="btn-primary text-sm"
          >
            <Plus size={16} />
            Schedule Custom
          </button>
        </div>
      </div>

      {/* Summary pills */}
      <div className="grid grid-cols-2 sm:grid-cols-5 gap-3">
        {[
          { label: 'Pending', value: stats.pending ?? 0, color: 'text-f1-gold', border: 'border-f1-gold/25' },
          { label: 'Paused', value: stats.paused ?? 0, color: 'text-purple-300', border: 'border-purple-500/25' },
          { label: 'Sent', value: stats.sent ?? 0, color: 'text-f1-teal', border: 'border-f1-teal/25' },
          { label: 'Failed', value: stats.failed ?? 0, color: 'text-f1-red', border: 'border-f1-red/25' },
          { label: 'Skipped', value: stats.skipped ?? 0, color: 'text-text-secondary', border: 'border-border' },
        ].map((s) => (
          <div key={s.label} className={`f1-card py-3.5 px-4 border ${s.border}`}>
            <p className="text-text-tertiary text-[11px] font-bold uppercase tracking-widest">{s.label}</p>
            <p className={`text-2xl font-black mt-0.5 ${s.color}`}>{s.value}</p>
          </div>
        ))}
      </div>

      {/* Next Alert Banner */}
      {nextAlert && (
        <div className="f1-card border border-f1-red/35 bg-f1-red/5 flex flex-col sm:flex-row sm:items-center gap-4">
          <div className="w-11 h-11 rounded-xl bg-f1-red/15 border border-f1-red/40 flex items-center justify-center flex-shrink-0">
            <CalendarClock size={20} className="text-f1-red" />
          </div>
          <div className="flex-1 min-w-0">
            <div className="flex items-center gap-2 flex-wrap">
              <span className="text-f1-red text-[10px] font-black uppercase tracking-widest">Next Scheduled Alert</span>
              <span className="badge bg-f1-gold/15 text-f1-gold border border-f1-gold/30 text-[10px]">
                {formatCountdown(nextAlert.scheduledFor, nowMs)}
              </span>
            </div>
            <p className="text-white font-bold text-sm mt-1 truncate">{nextAlert.title}</p>
            <p className="text-text-secondary text-xs truncate">
              {new Date(nextAlert.scheduledFor).toLocaleString()} · {nextAlert.body}
            </p>
          </div>
          <button
            onClick={() => openEditModal(nextAlert)}
            className="btn-secondary text-xs py-2 self-start sm:self-center flex-shrink-0"
          >
            <Edit2 size={13} />
            Edit
          </button>
        </div>
      )}

      {/* Collapsible Scheduler Status & Optional Backup Guide */}
      <div className="f1-card border border-f1-teal/25 bg-f1-teal/5 py-3.5 px-5">
        <button
          onClick={() => setShowSetupGuide((v) => !v)}
          className="flex items-center gap-2.5 w-full text-left"
        >
          <span className="w-2 h-2 rounded-full bg-f1-teal animate-pulse flex-shrink-0" />
          <span className="text-white font-semibold text-sm flex-1">
            Built-in Scheduler Active (checks every 60s + daily OpenF1 auto-sync)
          </span>
          <span className="text-[11px] text-text-tertiary hidden sm:inline mr-1">Optional backup</span>
          {showSetupGuide ? <ChevronDown size={15} className="text-text-tertiary" /> : <ChevronRight size={15} className="text-text-tertiary" />}
        </button>
        {showSetupGuide && (
          <div className="mt-4 space-y-3 text-xs text-text-secondary border-t border-border pt-3">
            <p>
              Your backend automatically checks for due alerts <strong className="text-white">every 60 seconds</strong> and auto-syncs the OpenF1 schedule <strong className="text-white">every 24 hours</strong> as long as UptimeRobot keeps Render awake.
            </p>
            <p className="text-text-tertiary">
              <strong className="text-white">Optional extra redundancy:</strong> If you ever want a second backup trigger via <a href="https://cron-job.org" target="_blank" rel="noopener noreferrer" className="text-f1-teal hover:underline">cron-job.org</a> (zero duplicate risk thanks to atomic locking), set <code className="text-f1-teal bg-f1-teal/10 px-1 rounded">CRON_SECRET</code> on Render and send header <code className="text-f1-gold bg-f1-gold/10 px-1 rounded">x-cron-secret</code> to:
            </p>
            <div className="flex items-center gap-2 p-2.5 rounded-lg bg-bg-primary border border-border">
              <code className="text-green-400 font-mono text-[11px] flex-1 break-all">POST {cronEndpoint}</code>
              <button onClick={() => copyText(cronEndpoint)} className="p-1.5 rounded hover:bg-bg-elevated text-text-tertiary hover:text-white">
                <Copy size={13} />
              </button>
            </div>
          </div>
        )}
      </div>

      {/* Filters & Search */}
      <div className="flex flex-col md:flex-row gap-3">
        <div className="flex gap-1.5 flex-wrap">
          {STATUS_TABS.map((tab) => (
            <button
              key={tab.key}
              onClick={() => {
                setStatusFilter(tab.key);
                setPage(1);
              }}
              className={`px-3 py-2 rounded-lg text-xs font-bold uppercase tracking-wide transition-all
                ${statusFilter === tab.key
                  ? 'bg-f1-red text-white shadow-red-glow'
                  : 'bg-bg-elevated text-text-secondary border border-border hover:border-f1-red/30 hover:text-white'}`}
            >
              {tab.label}
            </button>
          ))}
        </div>
        <div className="relative flex-1 min-w-[200px]">
          <Search size={15} className="absolute left-3 top-1/2 -translate-y-1/2 text-text-tertiary" />
          <input
            type="text"
            value={search}
            onChange={(e) => {
              setSearch(e.target.value);
              setPage(1);
            }}
            placeholder="Search race, session, title..."
            className="f1-input pl-9 py-2 text-sm"
          />
        </div>
      </div>

      {/* List */}
      <div className="f1-card p-0 overflow-hidden">
        {isLoading ? (
          <div className="flex items-center justify-center py-16">
            <div className="w-8 h-8 spinner" />
          </div>
        ) : items.length === 0 ? (
          <div className="text-center py-16 text-text-tertiary px-4">
            <CalendarClock size={40} className="mx-auto mb-3 opacity-25" />
            <p className="font-semibold text-white">No scheduled notifications found</p>
            <p className="text-xs mt-1">
              Click <strong>Sync OpenF1</strong> to auto-create alerts 10 min before every 2027 race session, or <strong>Schedule Custom</strong>.
            </p>
          </div>
        ) : (
          <div className="divide-y divide-border">
            {items.map((item) => {
              const sBadge = getSessionBadge(item);
              const isEditable = item.status === 'pending' || item.status === 'paused' || item.status === 'failed' || item.status === 'skipped';
              return (
                <div
                  key={item._id}
                  className="px-5 py-4 hover:bg-bg-elevated/40 transition-colors flex flex-col lg:flex-row lg:items-center gap-4"
                >
                  {/* Left: badges + text */}
                  <div className="flex-1 min-w-0 space-y-1.5">
                    <div className="flex items-center gap-2 flex-wrap">
                      <span className={`badge text-[10px] ${sBadge.className}`}>{sBadge.label}</span>
                      <span className={`badge text-[10px] uppercase ${statusBadgeClass(item.status)}`}>
                        {item.status === 'sent' && <CheckCircle size={10} className="mr-1" />}
                        {item.status === 'failed' && <XCircle size={10} className="mr-1" />}
                        {item.status}
                      </span>
                      {item.meetingName && (
                        <span className="text-text-tertiary text-xs font-semibold">{item.meetingName}</span>
                      )}
                      {item.isCustomized && item.source === 'openf1' && (
                        <span className="text-[10px] text-f1-teal bg-f1-teal/10 px-1.5 py-0.5 rounded font-semibold">
                          EDITED
                        </span>
                      )}
                    </div>

                    <p className="text-white font-bold text-sm leading-snug">{item.title}</p>
                    <p className="text-text-secondary text-xs">{item.body}</p>

                    <div className="flex items-center gap-3 flex-wrap pt-1 text-[11px] text-text-tertiary">
                      <span className="flex items-center gap-1 text-text-primary font-semibold">
                        <Clock size={11} className="text-f1-gold" />
                        {new Date(item.scheduledFor).toLocaleString('en-US', {
                          weekday: 'short',
                          month: 'short',
                          day: 'numeric',
                          year: 'numeric',
                          hour: '2-digit',
                          minute: '2-digit',
                        })}
                      </span>
                      {item.status === 'pending' && (
                        <span className="text-f1-gold font-semibold">
                          {formatCountdown(item.scheduledFor, nowMs)}
                        </span>
                      )}
                      {item.sessionStartUtc && (
                        <span>
                          Session: {new Date(item.sessionStartUtc).toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' })}
                        </span>
                      )}
                      <code className="text-[10px] font-mono text-f1-teal bg-f1-teal/10 px-1.5 py-0.5 rounded">
                        {item.navigationRoute || '/schedule'}
                      </code>
                    </div>

                    {item.errorMessage && (
                      <p className="text-red-400 text-[11px] pt-0.5">
                        Note: {item.errorMessage}
                      </p>
                    )}
                  </div>

                  {/* Right: actions */}
                  <div className="flex items-center gap-1.5 flex-shrink-0">
                    {(item.status === 'pending' || item.status === 'paused') && (
                      <button
                        onClick={() =>
                          toggleStatusMutation.mutate({
                            id: item._id,
                            status: item.status === 'pending' ? 'paused' : 'pending',
                          })
                        }
                        title={item.status === 'pending' ? 'Pause alert' : 'Resume alert'}
                        className="p-2 rounded-lg bg-bg-elevated hover:bg-border-highlight text-text-secondary hover:text-white transition-colors"
                      >
                        {item.status === 'pending' ? <Pause size={14} /> : <Play size={14} />}
                      </button>
                    )}
                    {isEditable && (
                      <button
                        onClick={() => openEditModal(item)}
                        title="Edit alert"
                        className="p-2 rounded-lg bg-bg-elevated hover:bg-border-highlight text-text-secondary hover:text-white transition-colors"
                      >
                        <Edit2 size={14} />
                      </button>
                    )}
                    <button
                      onClick={() => setConfirmSendNow(item)}
                      disabled={item.status === 'sending'}
                      title="Send now"
                      className="p-2 rounded-lg bg-bg-elevated hover:bg-f1-teal/20 text-text-secondary hover:text-f1-teal transition-colors disabled:opacity-40"
                    >
                      <Send size={14} />
                    </button>
                    <button
                      onClick={() => setConfirmDelete(item)}
                      disabled={item.status === 'sending'}
                      title="Delete alert"
                      className="p-2 rounded-lg bg-bg-elevated hover:bg-red-950/40 text-text-secondary hover:text-f1-red transition-colors disabled:opacity-40"
                    >
                      <Trash2 size={14} />
                    </button>
                  </div>
                </div>
              );
            })}
          </div>
        )}

        {data?.pagination && (
          <Pagination
            page={page}
            totalPages={data.pagination.pages}
            totalItems={data.pagination.total}
            itemName="scheduled notifications"
            setPage={setPage}
          />
        )}
      </div>

      {/* Create / Edit Modal */}
      {editModalOpen && (
        <div className="fixed inset-0 bg-black/75 flex items-center justify-center z-50 p-4 overflow-y-auto">
          <div className="f1-card max-w-xl w-full border border-border-highlight my-8">
            <div className="flex items-center justify-between mb-5">
              <h2 className="text-white font-black text-lg">
                {editingItem ? 'Edit Scheduled Notification' : 'Schedule Custom Notification'}
              </h2>
              <button
                onClick={() => setEditModalOpen(false)}
                className="p-1.5 rounded-lg text-text-tertiary hover:text-white hover:bg-bg-elevated"
              >
                <X size={18} />
              </button>
            </div>

            <form onSubmit={handleSave} className="space-y-4">
              {form.sessionStartUtc && (
                <div className="p-3 rounded-lg bg-bg-elevated border border-border flex flex-col sm:flex-row sm:items-center gap-3">
                  <div className="flex-1 text-xs text-text-secondary">
                    <span className="text-white font-bold">Session start (your local time): </span>
                    {new Date(form.sessionStartUtc).toLocaleString()}
                  </div>
                  <div className="flex items-center gap-2">
                    <span className="text-xs text-text-tertiary">Lead min:</span>
                    <input
                      type="number"
                      min={0}
                      max={1440}
                      value={form.leadMinutes}
                      onChange={(e) => applyLeadMinutes(e.target.value)}
                      className="f1-input w-20 py-1 px-2 text-xs text-center"
                    />
                  </div>
                </div>
              )}

              <div>
                <label className="f1-label">Title *</label>
                <input
                  type="text"
                  value={form.title}
                  onChange={(e) => setForm((p) => ({ ...p, title: e.target.value }))}
                  className="f1-input"
                  maxLength={100}
                  required
                />
                <p className="text-right text-text-tertiary text-[11px] mt-1">{form.title.length}/100</p>
              </div>

              <div>
                <label className="f1-label">Message Body *</label>
                <textarea
                  value={form.body}
                  onChange={(e) => setForm((p) => ({ ...p, body: e.target.value }))}
                  className="f1-textarea"
                  rows={3}
                  maxLength={500}
                  required
                />
                <p className="text-right text-text-tertiary text-[11px] mt-1">{form.body.length}/500</p>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label className="f1-label">Send At (Your Local Time) *</label>
                  <input
                    type="datetime-local"
                    value={form.scheduledForLocal}
                    onChange={(e) => setForm((p) => ({ ...p, scheduledForLocal: e.target.value }))}
                    className="f1-input"
                    required
                  />
                  {form.status === 'pending' &&
                    form.scheduledForLocal &&
                    new Date(form.scheduledForLocal).getTime() < nowMs - 30 * 60 * 1000 && (
                      <p className="text-f1-red text-[11px] mt-1">
                        This time is &gt;30 min in the past — cron will mark it skipped.
                      </p>
                    )}
                </div>
                <div>
                  <label className="f1-label">Status</label>
                  <select
                    value={form.status}
                    onChange={(e) => setForm((p) => ({ ...p, status: e.target.value }))}
                    className="f1-select"
                  >
                    <option value="pending">Pending (Active)</option>
                    <option value="paused">Paused</option>
                  </select>
                </div>
              </div>

              <div>
                <button
                  type="button"
                  onClick={() => {
                    const next = !showImage;
                    setShowImage(next);
                    if (!next) setForm((p) => ({ ...p, imageUrl: '', imagePublicId: '' }));
                  }}
                  className="text-xs font-semibold text-text-secondary hover:text-white"
                >
                  {showImage ? 'Remove Image' : '+ Add Optional Image'}
                </button>
              </div>

              {showImage && (
                <ImageUploader
                  value={form.imageUrl}
                  publicId={form.imagePublicId}
                  onChange={({ url, publicId }) => setForm((p) => ({ ...p, imageUrl: url, imagePublicId: publicId }))}
                  folder="boxbox/notifications"
                  label="Alert Image"
                />
              )}

              <NavigationPicker
                value={form.navigationRoute}
                onChange={(route) => setForm((p) => ({ ...p, navigationRoute: route }))}
                label="Opens Screen (on tap)"
              />

              <div className="flex gap-3 pt-2">
                <button type="button" onClick={() => setEditModalOpen(false)} className="btn-secondary flex-1 justify-center">
                  Cancel
                </button>
                <button type="submit" disabled={saveMutation.isPending} className="btn-primary flex-1 justify-center">
                  {saveMutation.isPending ? <Loader2 size={16} className="animate-spin" /> : null}
                  {editingItem ? 'Save Changes' : 'Schedule Notification'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Sync OpenF1 Modal */}
      {syncModalOpen && (
        <div className="fixed inset-0 bg-black/75 flex items-center justify-center z-50 p-4">
          <div className="f1-card max-w-md w-full border border-border-highlight">
            <h3 className="text-white font-black text-lg mb-2">Sync Season Schedule from OpenF1</h3>
            <p className="text-text-secondary text-xs mb-5">
              Creates alerts for every upcoming Practice, Qualifying, Sprint Qualifying, Sprint &amp; Race session. Pre-Season Testing and your edited/paused alerts are preserved.
            </p>
            <div className="space-y-4">
              <div>
                <label className="f1-label">Season Year</label>
                <input
                  type="number"
                  min={2024}
                  max={2035}
                  value={syncYear}
                  onChange={(e) => setSyncYear(Number(e.target.value))}
                  className="f1-input"
                />
              </div>
              <div>
                <label className="f1-label">Notify Minutes Before Session</label>
                <input
                  type="number"
                  min={0}
                  max={1440}
                  value={syncLeadMinutes}
                  onChange={(e) => setSyncLeadMinutes(Number(e.target.value))}
                  className="f1-input"
                />
                <p className="text-text-tertiary text-[11px] mt-1">Default is 10 minutes before start.</p>
              </div>
              <div className="flex gap-3 pt-2">
                <button onClick={() => setSyncModalOpen(false)} className="btn-secondary flex-1 justify-center">
                  Cancel
                </button>
                <button
                  onClick={() => syncMutation.mutate({ year: syncYear, leadMinutes: syncLeadMinutes })}
                  disabled={syncMutation.isPending}
                  className="btn-primary flex-1 justify-center"
                >
                  {syncMutation.isPending ? (
                    <>
                      <Loader2 size={15} className="animate-spin" />
                      Syncing...
                    </>
                  ) : (
                    <>
                      <RefreshCw size={15} />
                      Sync Now
                    </>
                  )}
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Confirm Send Now */}
      {confirmSendNow && (
        <div className="fixed inset-0 bg-black/75 flex items-center justify-center z-50 p-4">
          <div className="f1-card max-w-sm w-full border border-f1-teal/40">
            <h3 className="text-white font-bold mb-2">Send Right Now?</h3>
            <p className="text-text-secondary text-sm mb-4">
              This will immediately push <strong className="text-white">"{confirmSendNow.title}"</strong> to all users and mark it as <strong>sent</strong>.
            </p>
            <div className="flex gap-3">
              <button onClick={() => setConfirmSendNow(null)} className="btn-secondary flex-1 justify-center">
                Cancel
              </button>
              <button
                onClick={() => sendNowMutation.mutate(confirmSendNow._id)}
                disabled={sendNowMutation.isPending}
                className="btn-primary flex-1 justify-center"
              >
                {sendNowMutation.isPending ? 'Sending...' : 'Send Now'}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Confirm Delete */}
      {confirmDelete && (
        <div className="fixed inset-0 bg-black/75 flex items-center justify-center z-50 p-4">
          <div className="f1-card max-w-sm w-full border border-red-900/50">
            <h3 className="text-white font-bold mb-2">Delete Scheduled Alert?</h3>
            <p className="text-text-secondary text-sm mb-4">
              Remove <strong className="text-white">"{confirmDelete.title}"</strong>?
            </p>
            <div className="flex gap-3">
              <button onClick={() => setConfirmDelete(null)} className="btn-secondary flex-1 justify-center">
                Cancel
              </button>
              <button
                onClick={() => deleteMutation.mutate(confirmDelete._id)}
                disabled={deleteMutation.isPending}
                className="flex-1 bg-f1-red hover:bg-f1-red-dark text-white font-semibold px-4 py-2.5 rounded-lg"
              >
                {deleteMutation.isPending ? 'Deleting...' : 'Delete'}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default ScheduledNotifications;
