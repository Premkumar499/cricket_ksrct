import { useState, useRef } from "react";
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { useData } from "@/context/data-context";
import { ArrowLeft, Check, Plus, Trash2, Upload, X } from "lucide-react";
import { useNavigate } from "react-router-dom";
import { Label } from "@/components/ui/label";
import { toast } from "sonner";
import { resolveMediaUrl } from "@/lib/apiClient";
import { DeleteConfirmModal } from "@/components/ui/delete-confirm-modal";

const ALLOWED_TYPES = ["image/jpeg", "image/png", "image/webp"];

interface QueuedFile {
  id: string;
  file: File;
  previewUrl: string;
}

export default function ManageGallery() {
  const { galleryImages, uploadGalleryPhoto, deleteGalleryPhoto } = useData();
  const [deleteTargetId, setDeleteTargetId] = useState<string | null>(null);
  const [isBulkDeleteOpen, setIsBulkDeleteOpen] = useState(false);
  const [selectedIds, setSelectedIds] = useState<Set<string>>(new Set());
  const [isDeleting, setIsDeleting] = useState(false);

  const toggleSelect = (id: string) => {
    setSelectedIds((prev) => {
      const next = new Set(prev);
      if (next.has(id)) next.delete(id);
      else next.add(id);
      return next;
    });
  };

  const selectAll = () => {
    setSelectedIds(new Set(galleryImages.map((img) => img.id)));
  };
  const navigate = useNavigate();
  const [isAdding, setIsAdding] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [uploadProgress, setUploadProgress] = useState<{ current: number; total: number } | null>(null);

  const [category, setCategory] = useState<"opening" | "matches" | "awards">("matches");
  const [selectedFiles, setSelectedFiles] = useState<QueuedFile[]>([]);
  const [isDragging, setIsDragging] = useState(false);
  const fileInputRef = useRef<HTMLInputElement>(null);

  const handleFileSelect = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files && e.target.files.length > 0) {
      processFiles(e.target.files);
      e.target.value = "";
    }
  };

  const processFiles = (fileList: FileList) => {
    const validFiles: QueuedFile[] = [];
    Array.from(fileList).forEach((file) => {
      if (!ALLOWED_TYPES.includes(file.type)) {
        toast.error(`${file.name}: Please upload a JPG, PNG, or WebP image.`);
        return;
      }
      validFiles.push({
        id: `${file.name}-${file.size}-${Date.now()}-${Math.random().toString(36).slice(2)}`,
        file,
        previewUrl: URL.createObjectURL(file),
      });
    });

    if (validFiles.length > 0) {
      setSelectedFiles((prev) => [...prev, ...validFiles]);
    }
  };

  const removeQueuedFile = (id: string) => {
    setSelectedFiles((prev) => {
      const target = prev.find((item) => item.id === id);
      if (target) URL.revokeObjectURL(target.previewUrl);
      return prev.filter((item) => item.id !== id);
    });
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (selectedFiles.length === 0) {
      toast.error("Please select at least one image");
      return;
    }
    if (submitting) return;
    setSubmitting(true);
    setUploadProgress({ current: 0, total: selectedFiles.length });

    let successCount = 0;
    const failedFiles: string[] = [];

    for (let i = 0; i < selectedFiles.length; i++) {
      const item = selectedFiles[i];
      setUploadProgress({ current: i + 1, total: selectedFiles.length });
      try {
        await uploadGalleryPhoto(item.file, "", category);
        successCount++;
      } catch (err: unknown) {
        failedFiles.push(`${item.file.name}: ${(err instanceof Error ? err.message : undefined) || "Upload failed"}`);
      }
    }

    setSubmitting(false);
    setUploadProgress(null);

    if (successCount > 0) {
      toast.success(
        `${successCount} ${successCount === 1 ? "photo" : "photos"} uploaded & optimized to WebP`
      );
    }
    if (failedFiles.length > 0) {
      failedFiles.forEach((msg) => toast.error(msg));
    } else {
      resetForm();
    }
  };

  const resetForm = () => {
    setIsAdding(false);
    setCategory("matches");
    selectedFiles.forEach((item) => URL.revokeObjectURL(item.previewUrl));
    setSelectedFiles([]);
    setUploadProgress(null);
    if (fileInputRef.current) fileInputRef.current.value = "";
  };

  const handleDelete = (id: string) => {
    setDeleteTargetId(id);
  };

  const confirmDelete = async () => {
    if (!deleteTargetId) return;
    setIsDeleting(true);
    try {
      await deleteGalleryPhoto(deleteTargetId);
      setSelectedIds((prev) => {
        const next = new Set(prev);
        next.delete(deleteTargetId);
        return next;
      });
      toast.success("Photo deleted");
      setDeleteTargetId(null);
    } catch (err: unknown) {
      toast.error((err instanceof Error ? err.message : undefined) || "Failed to delete photo");
    } finally {
      setIsDeleting(false);
    }
  };

  const confirmBulkDelete = async () => {
    const ids = Array.from(selectedIds);
    if (ids.length === 0) return;
    setIsDeleting(true);
    try {
      const results = await Promise.allSettled(ids.map((id) => deleteGalleryPhoto(id)));
      const failed = results.filter((r) => r.status === "rejected").length;
      const succeeded = ids.length - failed;
      if (failed === 0) {
        toast.success(`Deleted ${succeeded} ${succeeded === 1 ? "photo" : "photos"}`);
      } else {
        toast.error(`Deleted ${succeeded} photos, ${failed} failed`);
      }
      setSelectedIds(new Set());
      setIsBulkDeleteOpen(false);
    } finally {
      setIsDeleting(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center gap-4">
        <Button variant="ghost" size="icon" onClick={() => navigate("/admin/dashboard")}>
          <ArrowLeft className="h-5 w-5" />
        </Button>
        <h2 className="text-3xl font-bold tracking-tight">Manage Gallery</h2>
      </div>

      {!isAdding ? (
        <div className="space-y-4">
          <Button onClick={() => setIsAdding(true)} className="w-full gap-2">
            <Plus className="h-4 w-4" /> Add New Photo
          </Button>

          {selectedIds.size > 0 && (
            <div className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-blue-200 bg-blue-50/80 p-3">
              <span className="text-sm font-semibold text-blue-900">
                {selectedIds.size} Selected
              </span>
              <div className="flex flex-wrap items-center gap-2">
                <Button
                  type="button"
                  variant="outline"
                  size="sm"
                  onClick={selectAll}
                  disabled={selectedIds.size === galleryImages.length}
                >
                  Select All
                </Button>
                <Button
                  type="button"
                  variant="destructive"
                  size="sm"
                  className="gap-1.5"
                  onClick={() => setIsBulkDeleteOpen(true)}
                >
                  <Trash2 className="h-3.5 w-3.5" />
                  Delete Selected
                </Button>
              </div>
            </div>
          )}

          <div className="grid grid-cols-2 md:grid-cols-3 gap-4">
            {galleryImages.map((img) => {
              const isSelected = selectedIds.has(img.id);
              return (
              <Card
                key={img.id}
                className={`overflow-hidden group relative bg-background transition-all ${
                  isSelected
                    ? "ring-2 ring-blue-600 border-blue-600 shadow-md"
                    : "border-border/60"
                }`}
              >
                <div className="aspect-square relative">
                  <img
                    src={resolveMediaUrl((img as any).thumbnailUrl || img.thumbnail_url || img.src || (img as any).imageUrl || img.image_url)}
                    alt={img.caption}
                    loading="lazy"
                    onClick={() => toggleSelect(img.id)}
                    className="h-full w-full object-cover transition-transform duration-500 cursor-pointer"
                  />
                  <button
                    type="button"
                    onClick={() => toggleSelect(img.id)}
                    aria-label={isSelected ? "Deselect photo" : "Select photo"}
                    className={`absolute top-2 left-2 h-7 w-7 rounded-md border-2 flex items-center justify-center shadow z-10 transition-colors ${
                      isSelected
                        ? "bg-blue-600 border-blue-600 text-white"
                        : "bg-white/90 border-slate-300 text-transparent hover:border-blue-500"
                    }`}
                  >
                    <Check className="h-4 w-4 stroke-[3]" />
                  </button>
                  <Button
                    variant="destructive"
                    size="icon"
                    onClick={() => handleDelete(img.id)}
                    className="absolute top-2 right-2 h-8 w-8 shadow-lg z-10"
                    title="Delete photo"
                  >
                    <Trash2 className="h-4 w-4" />
                  </Button>
                  {img.caption && (
                    <div className="absolute bottom-0 left-0 right-0 bg-black/60 p-2 text-center text-xs text-white truncate px-4">
                      {img.caption}
                    </div>
                  )}
                </div>
              </Card>
              );
            })}
          </div>
        </div>
      ) : (
        <Card>
          <CardHeader>
            <CardTitle>Add Photos</CardTitle>
            <CardDescription>
              Upload one or more JPG, PNG, or WebP images (automatically sanitized and converted to WebP).
            </CardDescription>
          </CardHeader>
          <CardContent>
            <form onSubmit={handleSubmit} className="space-y-6">
              <label
                htmlFor="gallery-file-upload"
                className={`block border-2 border-dashed rounded-xl p-6 text-center transition-colors cursor-pointer ${
                  isDragging
                    ? "border-primary bg-primary/5"
                    : "border-border"
                }`}
                onDragOver={(e) => {
                  e.preventDefault();
                  setIsDragging(true);
                }}
                onDragLeave={(e) => {
                  e.preventDefault();
                  setIsDragging(false);
                }}
                onDrop={(e) => {
                  e.preventDefault();
                  setIsDragging(false);
                  if (e.dataTransfer.files && e.dataTransfer.files.length > 0) {
                    processFiles(e.dataTransfer.files);
                  }
                }}
              >
                <input
                  id="gallery-file-upload"
                  type="file"
                  multiple
                  ref={fileInputRef}
                  className="sr-only"
                  accept="image/*"
                  onChange={handleFileSelect}
                />

                <div className="flex flex-col items-center gap-2 py-4">
                  <div className="p-4 bg-primary/10 rounded-full">
                    <Upload className="h-8 w-8 text-primary" />
                  </div>
                  <p className="text-lg font-medium text-foreground">
                    Click to upload or drag and drop
                  </p>
                  <p className="text-sm text-muted-foreground">
                    Select multiple images (any format)
                  </p>
                </div>
              </label>

              {selectedFiles.length > 0 && (
                <div className="space-y-2">
                  <Label>
                    Selected Photos ({selectedFiles.length})
                  </Label>
                  <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 gap-3">
                    {selectedFiles.map((item) => (
                      <div
                        key={item.id}
                        className="relative aspect-square rounded-lg overflow-hidden border border-border bg-muted/30"
                      >
                        <img
                          src={item.previewUrl}
                          alt={item.file.name}
                          className="h-full w-full object-cover"
                        />
                        <Button
                          type="button"
                          variant="destructive"
                          size="icon"
                          className="absolute top-1.5 right-1.5 h-6 w-6 rounded-full shadow"
                          onClick={() => removeQueuedFile(item.id)}
                          aria-label={`Remove ${item.file.name}`}
                          disabled={submitting}
                        >
                          <X className="h-3 w-3" />
                        </Button>
                      </div>
                    ))}
                  </div>
                </div>
              )}

              <div className="space-y-2">
                <Label>Category</Label>
                <select
                  value={category}
                  onChange={(e) => setCategory(e.target.value as "matches" | "opening" | "awards")}
                  disabled={submitting}
                  className="flex h-10 w-full sm:max-w-xs rounded-md border border-input bg-background px-3 py-2 text-sm"
                >
                  <option value="opening">Opening Ceremony</option>
                  <option value="matches">Matches</option>
                  <option value="awards">Awards</option>
                </select>
              </div>

              <div className="flex gap-2 pt-2">
                <Button
                  type="button"
                  variant="outline"
                  className="flex-1"
                  onClick={resetForm}
                  disabled={submitting}
                >
                  Cancel
                </Button>
                <Button
                  type="submit"
                  className="flex-1"
                  disabled={selectedFiles.length === 0 || submitting}
                >
                  {submitting && uploadProgress
                    ? `Uploading ${uploadProgress.current}/${uploadProgress.total}...`
                    : selectedFiles.length > 0
                      ? `Upload Photos (${selectedFiles.length})`
                      : "Upload Photos"}
                </Button>
              </div>
            </form>
          </CardContent>
        </Card>
      )}

      <DeleteConfirmModal
        open={Boolean(deleteTargetId)}
        onOpenChange={(open) => !open && setDeleteTargetId(null)}
        onConfirm={confirmDelete}
        title="Delete Photo?"
        description="Are you sure you want to delete this photo? This action cannot be undone."
        isLoading={isDeleting}
      />

      <DeleteConfirmModal
        open={isBulkDeleteOpen}
        onOpenChange={setIsBulkDeleteOpen}
        onConfirm={confirmBulkDelete}
        title={`Delete ${selectedIds.size} ${selectedIds.size === 1 ? "photo" : "photos"}?`}
        description="This action cannot be undone."
        isLoading={isDeleting}
      />
    </div>
  );
}
