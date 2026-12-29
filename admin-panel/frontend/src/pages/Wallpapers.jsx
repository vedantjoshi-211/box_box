import { useEffect, useRef, useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import {
  Image as ImageIcon,
  Upload,
  Trash2,
  Edit2,
  Download,
  Star,
  Search,
  Loader2,
  X,
  EyeOff,
} from 'lucide-react';
import { wallpapersApi } from '../services/api';
import Pagination from '../components/Pagination';
import toast from 'react-hot-toast';

const CATEGORIES = ['Cars', 'Drivers', 'Teams', 'Circuits', 'Minimal', 'Race Moments'];

const formatBytes = (bytes) => {
  if (!bytes) return '—';
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(0)} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(2)} MB`;
};

const resolutionBadge = (w, h) => {
  const maxDim = Math.max(w || 0, h || 0);
  if (maxDim >= 3200) return '4K';
  if (maxDim >= 2200) return '2K';
  if (maxDim >= 1200) return 'HD';
  return 'STD';
};

const Wallpapers = () => {
  const queryClient = useQueryClient();
  const fileInputRef = useRef(null);

  const [categoryFilter, setCategoryFilter] = useState('all');
  const [deviceFilter, setDeviceFilter] = useState('all');
  const [search, setSearch] = useState('');
  const [debouncedSearch, setDebouncedSearch] = useState('');
  const [page, setPage] = useState(1);

  // Upload / Edit modal state
  const [uploadOpen, setUploadOpen] = useState(false);
  const [uploadFile, setUploadFile] = useState(null);
  const [uploadPreview, setUploadPreview] = useState('');
  const [uploadTitle, setUploadTitle] = useState('');
  const [uploadCategory, setUploadCategory] = useState('Cars');
  const [uploadDeviceType, setUploadDeviceType] = useState('mobile');
  const [uploadTeam, setUploadTeam] = useState('');
  const [uploadFeatured, setUploadFeatured] = useState(false);
  const [uploadPublished, setUploadPublished] = useState(true);
  const [dragOver, setDragOver] = useState(false);

  const [editing, setEditing] = useState(null);
  const [editForm, setEditForm] = useState({
    title: '',
    category: 'Cars',
    deviceType: 'mobile',
    team: '',
    isFeatured: false,
    isPublished: true,
  });

  const [confirmDelete, setConfirmDelete] = useState(null);

  useEffect(() => {
    const t = setTimeout(() => {
      setDebouncedSearch(search.trim());
      setPage(1);
    }, 300);
    return () => clearTimeout(t);
  }, [search]);

  useEffect(() => {
    return () => {
      if (uploadPreview) URL.revokeObjectURL(uploadPreview);
    };
  }, [uploadPreview]);

  const { data, isLoading } = useQuery({
    queryKey: ['wallpapers', categoryFilter, deviceFilter, debouncedSearch, page],
    queryFn: () =>
      wallpapersApi
        .list({
          category: categoryFilter,
          deviceType: deviceFilter,
          search: debouncedSearch || undefined,
          page,
          limit: 24,
        })
        .then((r) => r.data),
  });

  const uploadMutation = useMutation({
    mutationFn: (formData) => wallpapersApi.upload(formData),
    onSuccess: () => {
      toast.success('Wallpaper uploaded!');
      resetUploadModal();
      queryClient.invalidateQueries(['wallpapers']);
    },
    onError: (e) => toast.error(e.response?.data?.error || 'Upload failed'),
  });

  const updateMutation = useMutation({
    mutationFn: ({ id, payload }) => wallpapersApi.update(id, payload),
    onSuccess: () => {
      toast.success('Wallpaper updated!');
      setEditing(null);
      queryClient.invalidateQueries(['wallpapers']);
    },
    onError: (e) => toast.error(e.response?.data?.error || 'Update failed'),
  });

  const deleteMutation = useMutation({
    mutationFn: (id) => wallpapersApi.delete(id),
    onSuccess: () => {
      toast.success('Wallpaper deleted');
      setConfirmDelete(null);
      queryClient.invalidateQueries(['wallpapers']);
    },
    onError: (e) => toast.error(e.response?.data?.error || 'Delete failed'),
  });

  const resetUploadModal = () => {
    setUploadOpen(false);
    setUploadFile(null);
    if (uploadPreview) URL.revokeObjectURL(uploadPreview);
    setUploadPreview('');
    setUploadTitle('');
    setUploadCategory('Cars');
    setUploadDeviceType('mobile');
    setUploadTeam('');
    setUploadFeatured(false);
    setUploadPublished(true);
    if (fileInputRef.current) fileInputRef.current.value = '';
  };

  const handleFileSelect = (file) => {
    if (!file) return;
    if (!['image/jpeg', 'image/jpg', 'image/png', 'image/webp'].includes(file.type)) {
      toast.error('Use JPG, PNG, or WebP images only');
      return;
    }
    if (file.size > 10 * 1024 * 1024) {
      toast.error('Wallpaper must be under 10 MB');
      return;
    }
    if (uploadPreview) URL.revokeObjectURL(uploadPreview);
    const objectUrl = URL.createObjectURL(file);
    setUploadFile(file);
    setUploadPreview(objectUrl);
    // Auto-detect Mobile (portrait) vs PC (landscape) from image dimensions
    const probe = new Image();
    probe.onload = () => {
      setUploadDeviceType(probe.naturalWidth > probe.naturalHeight ? 'pc' : 'mobile');
    };
    probe.src = objectUrl;
    if (!uploadTitle.trim()) {
      const cleanName = file.name.replace(/\.[^.]+$/, '').replace(/[-_]+/g, ' ').trim();
      setUploadTitle(cleanName.slice(0, 100));
    }
  };

  const handleUploadSubmit = (e) => {
    e.preventDefault();
    if (!uploadFile) return toast.error('Choose an image file');
    if (!uploadTitle.trim()) return toast.error('Title is required');

    const fd = new FormData();
    fd.append('image', uploadFile);
    fd.append('title', uploadTitle.trim());
    fd.append('category', uploadCategory);
    fd.append('deviceType', uploadDeviceType);
    fd.append('team', uploadTeam.trim());
    fd.append('isFeatured', String(uploadFeatured));
    fd.append('isPublished', String(uploadPublished));
    uploadMutation.mutate(fd);
  };

  const openEdit = (w) => {
    const inferred = w.deviceType || (w.width > w.height ? 'pc' : 'mobile');
    setEditing(w);
    setEditForm({
      title: w.title || '',
      category: w.category || 'Cars',
      deviceType: inferred,
      team: w.team || '',
      isFeatured: Boolean(w.isFeatured),
      isPublished: w.isPublished !== false,
    });
  };

  const stats = data?.stats || {};
  const wallpapers = data?.wallpapers || [];

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="page-header">
        <div>
          <h1 className="page-title">Wallpapers</h1>
          <p className="page-subtitle">
            Full-resolution F1 wallpapers stored in Cloudinary (`boxbox/wallpapers`)
          </p>
        </div>
        <button onClick={() => setUploadOpen(true)} className="btn-primary text-sm">
          <Upload size={16} />
          Upload Wallpaper
        </button>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
        <div className="f1-card py-3.5 px-4 border border-border-highlight">
          <p className="text-text-tertiary text-[11px] font-bold uppercase tracking-widest">Total</p>
          <p className="text-2xl font-black text-white mt-0.5">{stats.total ?? 0}</p>
        </div>
        <div className="f1-card py-3.5 px-4 border border-f1-teal/25">
          <p className="text-text-tertiary text-[11px] font-bold uppercase tracking-widest">Published</p>
          <p className="text-2xl font-black text-f1-teal mt-0.5">{stats.published ?? 0}</p>
        </div>
        <div className="f1-card py-3.5 px-4 border border-f1-gold/25">
          <p className="text-text-tertiary text-[11px] font-bold uppercase tracking-widest">Featured</p>
          <p className="text-2xl font-black text-f1-gold mt-0.5">{stats.featured ?? 0}</p>
        </div>
        <div className="f1-card py-3.5 px-4 border border-f1-red/25">
          <p className="text-text-tertiary text-[11px] font-bold uppercase tracking-widest">Downloads</p>
          <p className="text-2xl font-black text-f1-red mt-0.5">{stats.totalDownloads ?? 0}</p>
        </div>
      </div>

      {/* Filters */}
      <div className="flex flex-col gap-3">
        <div className="flex flex-wrap items-center gap-2">
          {[
            { key: 'all', label: 'All Devices' },
            { key: 'mobile', label: 'Mobile' },
            { key: 'pc', label: 'PC / Desktop' },
          ].map((d) => (
            <button
              key={d.key}
              onClick={() => {
                setDeviceFilter(d.key);
                setPage(1);
              }}
              className={`px-3 py-1.5 rounded-lg text-xs font-bold uppercase tracking-wide transition-all border
                ${deviceFilter === d.key
                  ? 'bg-f1-teal text-black border-f1-teal'
                  : 'bg-bg-elevated text-text-secondary border-border hover:border-f1-teal/40 hover:text-white'}`}
            >
              {d.label}
            </button>
          ))}
        </div>
        <div className="flex flex-col md:flex-row gap-3">
          <div className="flex gap-1.5 flex-wrap">
            {['all', ...CATEGORIES].map((cat) => (
              <button
                key={cat}
                onClick={() => {
                  setCategoryFilter(cat);
                  setPage(1);
                }}
                className={`px-3 py-2 rounded-lg text-xs font-bold uppercase tracking-wide transition-all
                  ${categoryFilter === cat
                    ? 'bg-f1-red text-white shadow-red-glow'
                    : 'bg-bg-elevated text-text-secondary border border-border hover:border-f1-red/30 hover:text-white'}`}
              >
                {cat}
              </button>
            ))}
          </div>
          <div className="relative flex-1 min-w-[200px]">
            <Search size={15} className="absolute left-3 top-1/2 -translate-y-1/2 text-text-tertiary" />
            <input
              type="text"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search title or team..."
              className="f1-input pl-9 py-2 text-sm"
            />
          </div>
        </div>
      </div>

      {/* Grid */}
      {isLoading ? (
        <div className="flex items-center justify-center py-20">
          <div className="w-8 h-8 spinner" />
        </div>
      ) : wallpapers.length === 0 ? (
        <div className="f1-card text-center py-20 text-text-tertiary">
          <ImageIcon size={44} className="mx-auto mb-3 opacity-25" />
          <p className="font-semibold text-white">No wallpapers uploaded yet</p>
          <p className="text-xs mt-1">Click <strong>Upload Wallpaper</strong> to add your first high-res wallpaper.</p>
        </div>
      ) : (
        <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4 gap-4">
          {wallpapers.map((w) => (
            <div
              key={w._id}
              className="f1-card p-0 overflow-hidden border border-border hover:border-f1-red/40 transition-colors flex flex-col"
            >
              <div className={`relative ${(w.deviceType || (w.width > w.height ? 'pc' : 'mobile')) === 'pc' ? 'aspect-[16/9]' : 'aspect-[9/16]'} bg-bg-primary overflow-hidden group`}>
                <img
                  src={w.thumbnailUrl || w.imageUrl}
                  alt={w.title}
                  className="w-full h-full object-cover"
                  loading="lazy"
                />
                <div className="absolute top-2 left-2 flex gap-1 flex-wrap">
                  <span className="px-1.5 py-0.5 rounded bg-f1-teal/90 text-black text-[10px] font-black uppercase">
                    {(w.deviceType || (w.width > w.height ? 'pc' : 'mobile')) === 'pc' ? 'PC' : 'MOBILE'}
                  </span>
                  <span className="px-1.5 py-0.5 rounded bg-black/80 text-white text-[10px] font-bold">
                    {resolutionBadge(w.width, w.height)}
                  </span>
                  {w.isFeatured && (
                    <span className="px-1.5 py-0.5 rounded bg-f1-gold/90 text-black text-[10px] font-black flex items-center gap-0.5">
                      <Star size={9} fill="currentColor" /> TOP
                    </span>
                  )}
                  {!w.isPublished && (
                    <span className="px-1.5 py-0.5 rounded bg-black/80 text-text-secondary text-[10px] font-bold flex items-center gap-0.5">
                      <EyeOff size={9} /> DRAFT
                    </span>
                  )}
                </div>
                <div className="absolute top-2 right-2 flex gap-1 opacity-0 group-hover:opacity-100 transition-opacity">
                  <button
                    onClick={() => openEdit(w)}
                    className="p-1.5 rounded bg-black/80 text-white hover:bg-f1-teal hover:text-black"
                    title="Edit"
                  >
                    <Edit2 size={13} />
                  </button>
                  <button
                    onClick={() => setConfirmDelete(w)}
                    className="p-1.5 rounded bg-black/80 text-white hover:bg-f1-red"
                    title="Delete"
                  >
                    <Trash2 size={13} />
                  </button>
                </div>
              </div>
              <div className="p-3 space-y-1 flex-1 flex flex-col">
                <p className="text-white font-bold text-sm truncate">{w.title}</p>
                <div className="flex items-center justify-between text-[11px] text-text-tertiary">
                  <span className="truncate">{w.team ? `${w.category} · ${w.team}` : w.category}</span>
                  <span className="flex items-center gap-1 flex-shrink-0 text-f1-teal font-semibold">
                    <Download size={10} /> {w.downloads || 0}
                  </span>
                </div>
                <p className="text-[10px] text-text-tertiary mt-auto pt-1">
                  {w.width && w.height ? `${w.width}×${w.height}` : '—'} · {formatBytes(w.bytes)}
                </p>
              </div>
            </div>
          ))}
        </div>
      )}

      {data?.pagination && (
        <Pagination
          page={page}
          totalPages={data.pagination.pages}
          totalItems={data.pagination.total}
          itemName="wallpapers"
          setPage={setPage}
        />
      )}

      {/* Upload Modal */}
      {uploadOpen && (
        <div className="fixed inset-0 bg-black/75 flex items-center justify-center z-50 p-4 overflow-y-auto">
          <div className="f1-card max-w-2xl w-full border border-border-highlight my-8">
            <div className="flex items-center justify-between mb-5">
              <h2 className="text-white font-black text-lg">Upload High-Res Wallpaper</h2>
              <button onClick={resetUploadModal} className="p-1.5 rounded-lg text-text-tertiary hover:text-white hover:bg-bg-elevated">
                <X size={18} />
              </button>
            </div>
            <form onSubmit={handleUploadSubmit} className="grid grid-cols-1 sm:grid-cols-5 gap-5">
              {/* Drop zone / preview */}
              <div className="sm:col-span-2">
                {uploadPreview ? (
                  <div className="relative aspect-[9/16] rounded-xl overflow-hidden border border-border">
                    <img src={uploadPreview} alt="Preview" className="w-full h-full object-cover" />
                    <button
                      type="button"
                      onClick={() => {
                        URL.revokeObjectURL(uploadPreview);
                        setUploadPreview('');
                        setUploadFile(null);
                        if (fileInputRef.current) fileInputRef.current.value = '';
                      }}
                      className="absolute top-2 right-2 p-1.5 rounded bg-black/80 text-white hover:bg-f1-red"
                    >
                      <X size={14} />
                    </button>
                  </div>
                ) : (
                  <div
                    onClick={() => fileInputRef.current?.click()}
                    onDragOver={(e) => { e.preventDefault(); setDragOver(true); }}
                    onDragLeave={() => setDragOver(false)}
                    onDrop={(e) => {
                      e.preventDefault();
                      setDragOver(false);
                      handleFileSelect(e.dataTransfer.files[0]);
                    }}
                    className={`aspect-[9/16] border-2 border-dashed rounded-xl p-4 flex flex-col items-center justify-center gap-2 cursor-pointer text-center transition-colors
                      ${dragOver ? 'border-f1-red bg-f1-red/5' : 'border-border hover:border-f1-red/50'}`}
                  >
                    <Upload size={26} className="text-f1-red" />
                    <p className="text-white text-xs font-semibold">Drop wallpaper or browse</p>
                    <p className="text-text-tertiary text-[10px]">JPG / PNG / WebP · Max 10 MB · Full res kept</p>
                  </div>
                )}
                <input
                  ref={fileInputRef}
                  type="file"
                  accept="image/jpeg,image/png,image/webp"
                  className="hidden"
                  onChange={(e) => handleFileSelect(e.target.files[0])}
                />
              </div>

              {/* Metadata */}
              <div className="sm:col-span-3 space-y-4">
                <div>
                  <label className="f1-label">Title *</label>
                  <input
                    type="text"
                    value={uploadTitle}
                    onChange={(e) => setUploadTitle(e.target.value)}
                    placeholder="Ferrari Night Race Livery"
                    className="f1-input"
                    maxLength={100}
                    required
                  />
                </div>
                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="f1-label">Category</label>
                    <select
                      value={uploadCategory}
                      onChange={(e) => setUploadCategory(e.target.value)}
                      className="f1-select"
                    >
                      {CATEGORIES.map((c) => <option key={c} value={c}>{c}</option>)}
                    </select>
                  </div>
                  <div>
                    <label className="f1-label">Device Type</label>
                    <select
                      value={uploadDeviceType}
                      onChange={(e) => setUploadDeviceType(e.target.value)}
                      className="f1-select"
                    >
                      <option value="mobile">Mobile (Portrait)</option>
                      <option value="pc">PC / Desktop (Landscape)</option>
                    </select>
                  </div>
                </div>
                <div>
                  <label className="f1-label">Team (optional)</label>
                  <input
                    type="text"
                    value={uploadTeam}
                    onChange={(e) => setUploadTeam(e.target.value)}
                    placeholder="Ferrari, McLaren, Red Bull..."
                    className="f1-input"
                    maxLength={60}
                  />
                </div>
                <div className="flex items-center gap-6 pt-1">
                  <label className="flex items-center gap-2 text-sm text-white cursor-pointer">
                    <input
                      type="checkbox"
                      checked={uploadFeatured}
                      onChange={(e) => setUploadFeatured(e.target.checked)}
                      className="accent-f1-gold"
                    />
                    Featured
                  </label>
                  <label className="flex items-center gap-2 text-sm text-white cursor-pointer">
                    <input
                      type="checkbox"
                      checked={uploadPublished}
                      onChange={(e) => setUploadPublished(e.target.checked)}
                      className="accent-f1-teal"
                    />
                    Published
                  </label>
                </div>
                <p className="text-[11px] text-text-tertiary">
                  Tip: 1440×3200 JPG/WebP (~1–3 MB) looks razor-sharp and saves Cloudinary quota.
                </p>
                <div className="flex gap-3 pt-2">
                  <button type="button" onClick={resetUploadModal} className="btn-secondary flex-1 justify-center">
                    Cancel
                  </button>
                  <button type="submit" disabled={uploadMutation.isPending} className="btn-primary flex-1 justify-center">
                    {uploadMutation.isPending ? (
                      <>
                        <Loader2 size={15} className="animate-spin" />
                        Uploading...
                      </>
                    ) : (
                      'Upload'
                    )}
                  </button>
                </div>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Edit Modal */}
      {editing && (
        <div className="fixed inset-0 bg-black/75 flex items-center justify-center z-50 p-4">
          <div className="f1-card max-w-md w-full border border-border-highlight">
            <div className="flex items-center justify-between mb-4">
              <h3 className="text-white font-black text-lg">Edit Wallpaper</h3>
              <button onClick={() => setEditing(null)} className="p-1.5 rounded-lg text-text-tertiary hover:text-white hover:bg-bg-elevated">
                <X size={18} />
              </button>
            </div>
            <form
              onSubmit={(e) => {
                e.preventDefault();
                updateMutation.mutate({ id: editing._id, payload: editForm });
              }}
              className="space-y-4"
            >
              <div>
                <label className="f1-label">Title *</label>
                <input
                  type="text"
                  value={editForm.title}
                  onChange={(e) => setEditForm((p) => ({ ...p, title: e.target.value }))}
                  className="f1-input"
                  maxLength={100}
                  required
                />
              </div>
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="f1-label">Category</label>
                  <select
                    value={editForm.category}
                    onChange={(e) => setEditForm((p) => ({ ...p, category: e.target.value }))}
                    className="f1-select"
                  >
                    {CATEGORIES.map((c) => <option key={c} value={c}>{c}</option>)}
                  </select>
                </div>
                <div>
                  <label className="f1-label">Device Type</label>
                  <select
                    value={editForm.deviceType}
                    onChange={(e) => setEditForm((p) => ({ ...p, deviceType: e.target.value }))}
                    className="f1-select"
                  >
                    <option value="mobile">Mobile (Portrait)</option>
                    <option value="pc">PC / Desktop (Landscape)</option>
                  </select>
                </div>
              </div>
              <div>
                <label className="f1-label">Team (optional)</label>
                <input
                  type="text"
                  value={editForm.team}
                  onChange={(e) => setEditForm((p) => ({ ...p, team: e.target.value }))}
                  className="f1-input"
                  maxLength={60}
                />
              </div>
              <div className="flex items-center gap-6">
                <label className="flex items-center gap-2 text-sm text-white cursor-pointer">
                  <input
                    type="checkbox"
                    checked={editForm.isFeatured}
                    onChange={(e) => setEditForm((p) => ({ ...p, isFeatured: e.target.checked }))}
                    className="accent-f1-gold"
                  />
                  Featured
                </label>
                <label className="flex items-center gap-2 text-sm text-white cursor-pointer">
                  <input
                    type="checkbox"
                    checked={editForm.isPublished}
                    onChange={(e) => setEditForm((p) => ({ ...p, isPublished: e.target.checked }))}
                    className="accent-f1-teal"
                  />
                  Published
                </label>
              </div>
              <div className="flex gap-3 pt-2">
                <button type="button" onClick={() => setEditing(null)} className="btn-secondary flex-1 justify-center">
                  Cancel
                </button>
                <button type="submit" disabled={updateMutation.isPending} className="btn-primary flex-1 justify-center">
                  {updateMutation.isPending ? 'Saving...' : 'Save Changes'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Confirm Delete */}
      {confirmDelete && (
        <div className="fixed inset-0 bg-black/75 flex items-center justify-center z-50 p-4">
          <div className="f1-card max-w-sm w-full border border-red-900/50">
            <h3 className="text-white font-bold mb-2">Delete Wallpaper?</h3>
            <p className="text-text-secondary text-sm mb-5">
              This removes <strong className="text-white">"{confirmDelete.title}"</strong> from both MongoDB and Cloudinary.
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

export default Wallpapers;
