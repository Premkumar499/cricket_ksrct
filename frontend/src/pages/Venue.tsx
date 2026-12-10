import { useState, useRef } from "react";
import { DeleteConfirmModal } from "@/components/ui/delete-confirm-modal";
import AppLayout from "@/components/layout/AppLayout";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import {
  MapPin,
  Navigation,
  Image as ImageIcon,
  Upload,
  Edit2,
  Trash2,
  Plus,
  Save,
  X,
  Info,
} from "lucide-react";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { toast } from "sonner";
import { useData } from "@/context/data-context";
import type { VenueItem } from "@/types/api";
import { resolveMediaUrl } from "@/lib/apiClient";

const Venue = () => {
  const { venues, createVenue, updateVenue, uploadVenuePhoto, deleteVenue } = useData();
  const isAdmin = false;

  const [editingId, setEditingId] = useState<string | null>(null);
  const [editForm, setEditForm] = useState<{
    name: string;
    description: string;
    address: string;
    mapLink: string;
  }>({ name: "", description: "", address: "", mapLink: "" });
  const [uploadingVenueId, setUploadingVenueId] = useState<string | null>(null);
  const [previewImage, setPreviewImage] = useState<{ src: string; name: string } | null>(null);
  const fileInputRef = useRef<HTMLInputElement>(null);

  const handleAddNew = async () => {
    try {
      const created = await createVenue({
        name: "New Match Ground",
        address: "Tiruchengode / Erode",
        description: "Tournament match ground",
        map_link: "https://maps.google.com",
      });
      if (created?.id) {
        setEditingId(created.id);
        setEditForm({
          name: "New Match Ground",
          description: "Tournament match ground",
          address: "Tiruchengode / Erode",
          mapLink: "https://maps.google.com",
        });
      }
      toast.success("Venue created");
    } catch (err: unknown) {
      toast.error((err instanceof Error ? err.message : undefined) || "Failed to add venue");
    }
  };

  const [deleteTargetId, setDeleteTargetId] = useState<string | null>(null);
  const [isDeleting, setIsDeleting] = useState(false);

  const handleDelete = (id: string) => {
    setDeleteTargetId(id);
  };

  const confirmDelete = async () => {
    if (!deleteTargetId) return;
    setIsDeleting(true);
    try {
      await deleteVenue(deleteTargetId);
      toast.success("Venue deleted");
      setDeleteTargetId(null);
    } catch (err: unknown) {
      toast.error((err instanceof Error ? err.message : undefined) || "Failed to delete venue");
    } finally {
      setIsDeleting(false);
    }
  };

  const handleStartEdit = (venue: VenueItem) => {
    setEditingId(venue.id);
    setEditForm({
      name: venue.name,
      description: venue.description || "",
      address: venue.address || "",
      mapLink: venue.mapLink || venue.map_link || "",
    });
  };

  const handleSaveEdit = async () => {
    if (!editingId) return;
    try {
      await updateVenue(editingId, {
        name: editForm.name,
        description: editForm.description || null,
        address: editForm.address,
        map_link: editForm.mapLink || null,
      });
      setEditingId(null);
      toast.success("Venue updated");
    } catch (err: unknown) {
      toast.error((err instanceof Error ? err.message : undefined) || "Failed to update venue");
    }
  };

  const handleImageClick = (id: string) => {
    if (!isAdmin) return;
    setUploadingVenueId(id);
    fileInputRef.current?.click();
  };

  const handleFileChange = async (event: React.ChangeEvent<HTMLInputElement>) => {
    const file = event.target.files?.[0];
    if (file && uploadingVenueId !== null) {
      try {
        await uploadVenuePhoto(uploadingVenueId, file);
        toast.success("Ground photo uploaded");
      } catch (err: unknown) {
        toast.error((err instanceof Error ? err.message : undefined) || "Failed to upload ground photo");
      } finally {
        setUploadingVenueId(null);
      }
    }
    if (event.target) event.target.value = "";
  };

  return (
    <AppLayout>
      <div className="p-4 space-y-8 pb-20">
        <div className="flex justify-between items-center">
          <h1 className="text-2xl font-bold text-foreground">Venue Details</h1>
          {isAdmin && (
            <Button onClick={handleAddNew} className="gap-2">
              <Plus className="h-4 w-4" /> Add Venue
            </Button>
          )}
        </div>

        <Card className="p-3.5 sm:p-5 bg-primary/5 border border-primary/20 backdrop-blur-sm rounded-xl mb-4 sm:mb-6">
          <div className="flex items-start gap-2.5 sm:gap-3">
            <Info className="h-4 w-4 sm:h-5 sm:w-5 text-primary mt-0.5 sm:mt-1 flex-shrink-0" />
            <div className="space-y-1.5 sm:space-y-2">
              <h3 className="font-bold text-base sm:text-lg text-foreground">Venue Instructions</h3>
              <ul className="list-disc pl-4 sm:pl-5 space-y-1 text-xs sm:text-sm text-foreground/80 text-justify">
                <li>Matches are to be played on matting wickets only.</li>
                <li>
                  Teams are required to report to their respective sessions at least 45 minutes
                  before the scheduled start time.
                </li>
                <li>
                  Transportation from the accommodation venue to the match ground will be provided
                  free of cost.
                </li>
              </ul>
            </div>
          </div>
        </Card>

        {isAdmin && (
          <input
            type="file"
            ref={fileInputRef}
            className="hidden"
            onChange={handleFileChange}
            accept="image/*"
          />
        )}

        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          {venues.map((venue) => {
            const imgSrc = resolveMediaUrl(venue.image_url || venue.image);
            const mapHref = venue.mapLink || venue.map_link;
            return (
              <Card
                key={venue.id}
                className="glass-card overflow-hidden group transition-all duration-300 relative"
              >
                {isAdmin && editingId !== venue.id && (
                  <div className="absolute top-2 right-2 z-10 flex gap-2">
                    <Button
                      size="icon"
                      variant="secondary"
                      className="h-8 w-8 bg-background/80"
                      onClick={() => handleStartEdit(venue)}
                    >
                      <Edit2 className="h-4 w-4 text-primary" />
                    </Button>
                    <Button
                      size="icon"
                      variant="destructive"
                      className="h-8 w-8"
                      onClick={() => handleDelete(venue.id)}
                    >
                      <Trash2 className="h-4 w-4" />
                    </Button>
                  </div>
                )}

                <div
                  className={`w-full h-48 bg-secondary/5 border-b border-border/50 flex flex-col items-center justify-center text-muted-foreground transition-colors relative ${
                    imgSrc || isAdmin ? "cursor-pointer" : ""
                  }`}
                  onClick={() => {
                    if (isAdmin) {
                      handleImageClick(venue.id);
                    } else if (imgSrc) {
                      setPreviewImage({ src: imgSrc, name: venue.name });
                    }
                  }}
                >
                  {imgSrc ? (
                    <img
                      src={imgSrc}
                      alt={venue.name}
                      loading="lazy"
                      className="w-full h-full object-cover"
                    />
                  ) : (
                    <>
                      <ImageIcon className="h-10 w-10 mb-2 opacity-50" />
                      <span className="text-sm font-medium flex items-center gap-2">
                        Photo to be uploaded {isAdmin && <Upload className="h-3 w-3" />}
                      </span>
                    </>
                  )}

                  {isAdmin && imgSrc && (
                    <div className="absolute inset-0 bg-black/40 flex items-center justify-center opacity-0 transition-opacity">
                      <span className="text-white font-medium flex items-center gap-2">
                        <Upload className="h-4 w-4" /> Change Photo
                      </span>
                    </div>
                  )}
                </div>

                <div className="p-4 relative">
                  {editingId === venue.id ? (
                    <div className="space-y-4 animate-in fade-in slide-in-from-bottom-2">
                      <div className="space-y-2">
                        <Input
                          value={editForm.name}
                          onChange={(e) => setEditForm({ ...editForm, name: e.target.value })}
                          placeholder="Venue Name"
                          className="font-bold text-lg"
                        />
                        <Textarea
                          value={editForm.description || ""}
                          onChange={(e) =>
                            setEditForm({ ...editForm, description: e.target.value })
                          }
                          placeholder="Description"
                        />
                        <Input
                          value={editForm.address}
                          onChange={(e) => setEditForm({ ...editForm, address: e.target.value })}
                          placeholder="Address"
                        />
                        <Input
                          value={editForm.mapLink}
                          onChange={(e) => setEditForm({ ...editForm, mapLink: e.target.value })}
                          placeholder="Google Maps Link"
                        />
                      </div>
                      <div className="flex justify-end gap-2">
                        <Button variant="outline" onClick={() => setEditingId(null)}>
                          <X className="h-4 w-4 mr-1" /> Cancel
                        </Button>
                        <Button onClick={handleSaveEdit}>
                          <Save className="h-4 w-4 mr-1" /> Save
                        </Button>
                      </div>
                    </div>
                  ) : (
                    <>
                      <h2 className="text-lg font-bold text-foreground mb-1 font-serif pr-20">
                        {venue.name}
                      </h2>
                      {venue.description && (
                        <p className="text-base text-foreground/90 mb-2 font-serif px-1">
                          {venue.description}
                        </p>
                      )}
                      <div className="flex items-start gap-2 text-sm text-muted-foreground mb-4">
                        <MapPin className="h-4 w-4 mt-0.5 text-primary flex-shrink-0" />
                        <span>{venue.address}</span>
                      </div>
                      {mapHref && (
                        <Button
                          className="w-full bg-primary text-primary-foreground shadow-md"
                          asChild
                        >
                          <a href={mapHref} target="_blank" rel="noopener noreferrer">
                            <Navigation className="h-4 w-4 mr-2" />
                            Get Directions
                          </a>
                        </Button>
                      )}
                    </>
                  )}
                </div>
              </Card>
            );
          })}
        </div>

        <Dialog
          open={Boolean(previewImage)}
          onOpenChange={(open) => {
            if (!open) setPreviewImage(null);
          }}
        >
          <DialogContent className="max-w-2xl p-4 sm:p-6">
            <DialogHeader>
              <DialogTitle className="pr-8 truncate">
                {previewImage?.name || "Venue Photo"}
              </DialogTitle>
            </DialogHeader>
            {previewImage && (
              <div className="max-h-[70vh] overflow-hidden rounded-lg bg-muted/30 flex items-center justify-center">
                <img
                  src={previewImage.src}
                  alt={previewImage.name}
                  className="max-h-[70vh] w-auto object-contain"
                />
              </div>
            )}
          </DialogContent>
        </Dialog>
      </div>

      <DeleteConfirmModal
        open={Boolean(deleteTargetId)}
        onOpenChange={(open) => !open && setDeleteTargetId(null)}
        onConfirm={confirmDelete}
        title="Delete Venue?"
        description="Are you sure you want to delete this venue? This action cannot be undone."
        isLoading={isDeleting}
      />
    </AppLayout>
  );
};

export default Venue;
