import { useState, useRef } from "react";
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { useData } from "@/context/DataContext";
import { ArrowLeft, Plus, Trash2, Upload, X } from "lucide-react";
import { useNavigate } from "react-router-dom";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { toast } from "sonner";
import { resolveMediaUrl } from "@/lib/apiClient";

const MAX_FILE_SIZE = 5 * 1024 * 1024; // 5 MB (server converts & optimizes to WebP)

export default function ManageGallery() {
  const { galleryImages, uploadGalleryPhoto, deleteGalleryPhoto } = useData();
  const navigate = useNavigate();
  const [isAdding, setIsAdding] = useState(false);
  const [submitting, setSubmitting] = useState(false);

  const [caption, setCaption] = useState("");
  const [category, setCategory] = useState<"opening" | "matches" | "awards">("matches");
  const [selectedFile, setSelectedFile] = useState<File | null>(null);
  const [previewUrl, setPreviewUrl] = useState<string | null>(null);
  const [isDragging, setIsDragging] = useState(false);
  const fileInputRef = useRef<HTMLInputElement>(null);

  const handleFileSelect = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files && e.target.files[0]) {
      processFile(e.target.files[0]);
    }
  };

  const processFile = (file: File) => {
    if (file.size > MAX_FILE_SIZE) {
      toast.error("File size too large. Max 5MB permitted.");
      return;
    }

    if (!["image/jpeg", "image/png", "image/webp"].includes(file.type)) {
      toast.error("Please upload a JPG, PNG, or WebP image");
      return;
    }

    setSelectedFile(file);
    setPreviewUrl(URL.createObjectURL(file));
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedFile) {
      toast.error("Please select an image first");
      return;
    }
    if (submitting) return;
    setSubmitting(true);
    try {
      await uploadGalleryPhoto(selectedFile, caption, category);
      resetForm();
      toast.success("Photo uploaded & optimized to WebP");
    } catch (err: any) {
      toast.error(err?.message || "Failed to upload photo");
    } finally {
      setSubmitting(false);
    }
  };

  const resetForm = () => {
    setIsAdding(false);
    setCaption("");
    setCategory("matches");
    setSelectedFile(null);
    if (previewUrl) URL.revokeObjectURL(previewUrl);
    setPreviewUrl(null);
    if (fileInputRef.current) fileInputRef.current.value = "";
  };

  const handleDelete = async (id: string) => {
    if (!confirm("Are you sure you want to delete this photo?")) return;
    try {
      await deleteGalleryPhoto(id);
      toast.success("Photo deleted");
    } catch (err: any) {
      toast.error(err?.message || "Failed to delete photo");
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

          <div className="grid grid-cols-2 md:grid-cols-3 gap-4">
            {galleryImages.map((img: any) => (
              <Card
                key={img.id}
                className="overflow-hidden group relative bg-background border-border/60"
              >
                <div className="aspect-square relative">
                  <img
                    src={resolveMediaUrl(img.thumbnail_url || img.src || img.image_url)}
                    alt={img.caption}
                    loading="lazy"
                    className="h-full w-full object-cover transition-transform duration-500 group-hover:scale-105"
                  />
                  <div className="absolute inset-0 bg-black/40 opacity-0 group-hover:opacity-100 transition-opacity flex items-center justify-center gap-2">
                    <Button
                      variant="destructive"
                      size="icon"
                      onClick={() => handleDelete(img.id)}
                      className="shadow-lg"
                    >
                      <Trash2 className="h-4 w-4" />
                    </Button>
                  </div>
                  <div className="absolute bottom-0 left-0 right-0 bg-black/60 p-2 text-center text-xs text-white truncate px-4">
                    {img.caption}
                  </div>
                </div>
              </Card>
            ))}
          </div>
        </div>
      ) : (
        <Card>
          <CardHeader>
            <CardTitle>Add Photo</CardTitle>
            <CardDescription>
              Upload a JPG, PNG, or WebP image (automatically sanitized and converted to WebP).
            </CardDescription>
          </CardHeader>
          <CardContent>
            <form onSubmit={handleSubmit} className="space-y-6">
              <div
                className={`border-2 border-dashed rounded-xl p-8 text-center transition-colors cursor-pointer ${
                  isDragging
                    ? "border-primary bg-primary/5"
                    : "border-border hover:border-primary/50 hover:bg-muted/30"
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
                  if (e.dataTransfer.files?.[0]) processFile(e.dataTransfer.files[0]);
                }}
                onClick={() => fileInputRef.current?.click()}
              >
                <input
                  type="file"
                  ref={fileInputRef}
                  className="hidden"
                  accept="image/jpeg,image/png,image/webp"
                  onChange={handleFileSelect}
                />

                {previewUrl ? (
                  <div className="relative inline-block group">
                    <img src={previewUrl} alt="Preview" className="max-h-64 rounded-lg shadow-md" />
                    <Button
                      type="button"
                      variant="destructive"
                      size="icon"
                      className="absolute -top-2 -right-2 h-6 w-6 rounded-full"
                      onClick={(e) => {
                        e.stopPropagation();
                        setSelectedFile(null);
                        setPreviewUrl(null);
                        if (fileInputRef.current) fileInputRef.current.value = "";
                      }}
                    >
                      <X className="h-3 w-3" />
                    </Button>
                  </div>
                ) : (
                  <div className="flex flex-col items-center gap-2 py-4">
                    <div className="p-4 bg-primary/10 rounded-full">
                      <Upload className="h-8 w-8 text-primary" />
                    </div>
                    <p className="text-lg font-medium text-foreground">
                      Click to upload or drag and drop
                    </p>
                    <p className="text-sm text-muted-foreground">JPG, PNG, WebP (max 5MB)</p>
                  </div>
                )}
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div className="space-y-2">
                  <Label>Category</Label>
                  <select
                    value={category}
                    onChange={(e) => setCategory(e.target.value as any)}
                    className="flex h-10 w-full rounded-md border border-input bg-background px-3 py-2 text-sm"
                  >
                    <option value="opening">Opening Ceremony</option>
                    <option value="matches">Matches</option>
                    <option value="awards">Awards</option>
                  </select>
                </div>
                <div className="space-y-2">
                  <Label>Caption</Label>
                  <Input
                    required
                    placeholder="Enter image caption..."
                    value={caption}
                    onChange={(e) => setCaption(e.target.value)}
                  />
                </div>
              </div>

              <div className="flex gap-2 pt-2">
                <Button type="button" variant="outline" className="flex-1" onClick={resetForm}>
                  Cancel
                </Button>
                <Button
                  type="submit"
                  className="flex-1"
                  disabled={!selectedFile || submitting}
                >
                  {submitting ? "Uploading..." : "Save Photo"}
                </Button>
              </div>
            </form>
          </CardContent>
        </Card>
      )}
    </div>
  );
}
