import { useState } from "react";
import { DeleteConfirmModal } from "@/components/ui/delete-confirm-modal";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { useData } from "@/context/data-context";
import { ArrowLeft, Plus, Trash2, MapPin, Pencil } from "lucide-react";
import { useNavigate } from "react-router-dom";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { toast } from "sonner";
import { apiRequest } from "@/lib/apiClient";
import { useQueryClient } from "@tanstack/react-query";

export default function ManageVenues() {
  const { venues, createVenue, deleteVenue } = useData();
  const queryClient = useQueryClient();
  const navigate = useNavigate();
  const [isAdding, setIsAdding] = useState(false);
  const [editingVenueId, setEditingVenueId] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);
  const [deleteTargetId, setDeleteTargetId] = useState<string | null>(null);
  const [isDeleting, setIsDeleting] = useState(false);

  const [formData, setFormData] = useState({
    name: "",
    address: "",
    description: "",
    mapLink: "",
  });

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (submitting) return;
    setSubmitting(true);
    try {
      if (editingVenueId) {
        await apiRequest(`/venues/${editingVenueId}`, {
          method: "PATCH",
          body: {
            name: formData.name,
            address: formData.address,
            description: formData.description || null,
            map_link: formData.mapLink || "https://maps.google.com",
          },
        });
      } else {
        await createVenue({
          name: formData.name,
          address: formData.address,
          description: formData.description || null,
          image_url: null,
          map_link: formData.mapLink || "https://maps.google.com",
        });
      }
      await queryClient.invalidateQueries({ queryKey: ["venues"] });
      setIsAdding(false);
      setEditingVenueId(null);
      setFormData({ name: "", address: "", description: "", mapLink: "" });
      toast.success(editingVenueId ? "Venue updated successfully" : "Venue added successfully");
    } catch (err: unknown) {
      toast.error((err instanceof Error ? err.message : undefined) || "Failed to add venue");
    } finally {
      setSubmitting(false);
    }
  };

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

  return (
    <div className="space-y-6">
      <div className="flex items-center gap-4">
        <Button variant="ghost" size="icon" onClick={() => navigate("/admin/dashboard")}>
          <ArrowLeft className="h-5 w-5" />
        </Button>
        <h2 className="text-3xl font-bold tracking-tight">Manage Venues ({venues.length})</h2>
      </div>

      {!isAdding ? (
        <div className="space-y-4">
          <Button onClick={() => setIsAdding(true)} className="w-full gap-2">
            <Plus className="h-4 w-4" /> Add New Venue
          </Button>

          <div className="grid gap-4">
            {venues.map((venue) => (
              <Card key={venue.id}>
                <CardContent className="flex items-center justify-between p-4">
                  <div>
                    <p className="font-semibold text-lg">{venue.name}</p>
                    <div className="flex items-center gap-1 text-sm text-muted-foreground">
                      <MapPin className="h-3 w-3" />
                      {venue.address}
                    </div>
                  </div>
                  <div className="flex items-center gap-1">
                    <Button
                      variant="ghost"
                      size="icon"
                      onClick={() => {
                        setEditingVenueId(venue.id);
                        setFormData({
                          name: venue.name || "",
                          address: venue.address || "",
                          description: venue.description || "",
                          mapLink: venue.map_link || venue.mapLink || "",
                        });
                        setIsAdding(true);
                      }}
                    >
                      <Pencil className="h-4 w-4" />
                    </Button>
                    <Button
                      variant="ghost"
                      size="icon"
                      className="text-destructive"
                      onClick={() => handleDelete(venue.id)}
                    >
                      <Trash2 className="h-4 w-4" />
                    </Button>
                  </div>
                </CardContent>
              </Card>
            ))}
          </div>
        </div>
      ) : (
        <Card>
          <CardHeader>
            <CardTitle>Add Venue</CardTitle>
          </CardHeader>
          <CardContent>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div className="space-y-2">
                <Label>Venue Name</Label>
                <Input
                  required
                  value={formData.name}
                  onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                />
              </div>
              <div className="space-y-2">
                <Label>Address</Label>
                <Input
                  required
                  value={formData.address}
                  onChange={(e) => setFormData({ ...formData, address: e.target.value })}
                />
              </div>
              <div className="space-y-2">
                <Label>Description / Distance Info (Optional)</Label>
                <Input
                  value={formData.description}
                  onChange={(e) => setFormData({ ...formData, description: e.target.value })}
                />
              </div>
              <div className="space-y-2">
                <Label>Map Link (Optional)</Label>
                <Input
                  value={formData.mapLink}
                  onChange={(e) => setFormData({ ...formData, mapLink: e.target.value })}
                />
              </div>

              <div className="flex gap-2 pt-4">
                <Button
                  type="button"
                  variant="outline"
                  className="flex-1"
                  onClick={() => {
                    setIsAdding(false);
                    setEditingVenueId(null);
                  }}
                >
                  Cancel
                </Button>
                <Button type="submit" className="flex-1" disabled={submitting}>
                  {submitting ? "Saving..." : "Save Venue"}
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
        title="Delete Venue?"
        description="Are you sure you want to delete this venue? This action cannot be undone."
        isLoading={isDeleting}
      />
    </div>
  );
}
