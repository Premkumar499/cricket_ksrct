import { useEffect, useState } from "react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Building, Plus, Pencil, Trash2, ArrowLeft } from "lucide-react";
import { useNavigate } from "react-router-dom";
import { toast } from "sonner";
import { apiRequest } from "@/lib/apiClient";
import type { AccommodationItem } from "@/types/api";

export default function ManageAccommodation() {
  const navigate = useNavigate();
  const [items, setItems] = useState<AccommodationItem[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [isSaving, setIsSaving] = useState(false);
  const [isFormOpen, setIsFormOpen] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [form, setForm] = useState({
    name: "",
    type: "Participants Accommodation",
    address: "",
    distance: "",
    checkIn: "12:00 PM",
    checkOut: "11:00 AM",
    contact: "",
    image: "",
    mapQuery: "K.S. Rangasamy College of Technology, Tiruchengode",
  });

  useEffect(() => {
    let active = true;
    apiRequest<AccommodationItem[]>("/logistics/accommodations")
      .then((data) => {
        if (active && Array.isArray(data)) {
          setItems(data);
        }
      })
      .catch(() => {
        if (active) {
          toast.error("Failed to load accommodations");
        }
      })
      .finally(() => {
        if (active) setIsLoading(false);
      });
    return () => {
      active = false;
    };
  }, []);

  const openAdd = () => {
    setEditingId(null);
    setForm({
      name: "",
      type: "Participants Accommodation",
      address: "",
      distance: "",
      checkIn: "12:00 PM",
      checkOut: "11:00 AM",
      contact: "",
      image: "",
      mapQuery: "K.S. Rangasamy College of Technology, Tiruchengode",
    });
    setIsFormOpen(true);
  };

  const openEdit = (acc: AccommodationItem) => {
    setEditingId(acc.id);
    setForm({
      name: acc.name || "",
      type: acc.type || "Participants Accommodation",
      address: acc.address || "",
      distance: acc.distance || "",
      checkIn: acc.checkIn || "12:00 PM",
      checkOut: acc.checkOut || "11:00 AM",
      contact: acc.contact || "",
      image: acc.image || "",
      mapQuery: acc.mapQuery || "",
    });
    setIsFormOpen(true);
  };

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!form.name.trim()) {
      toast.error("Name is required");
      return;
    }
    setIsSaving(true);
    try {
      if (editingId) {
        const updated = await apiRequest<AccommodationItem>(
          `/logistics/accommodations/${editingId}`,
          { method: "PATCH", body: form }
        );
        setItems((prev) => prev.map((item) => (item.id === editingId ? updated : item)));
        toast.success("Accommodation updated");
      } else {
        const created = await apiRequest<AccommodationItem>("/logistics/accommodations", {
          method: "POST",
          body: {
            ...form,
            facilities: ["Wi-Fi", "Attached Bathroom", "Hot Water", "Common Room"],
          },
        });
        setItems((prev) => [created, ...prev]);
        toast.success("Accommodation added");
      }
      setIsFormOpen(false);
      setEditingId(null);
    } catch (err: unknown) {
      const message = err instanceof Error ? err.message : "Failed to save accommodation";
      toast.error(message);
    } finally {
      setIsSaving(false);
    }
  };

  const handleDelete = async (id: string) => {
    try {
      await apiRequest(`/logistics/accommodations/${id}`, { method: "DELETE" });
      setItems((prev) => prev.filter((item) => item.id !== id));
      toast.success("Accommodation removed");
    } catch (err: unknown) {
      const message = err instanceof Error ? err.message : "Failed to remove accommodation";
      toast.error(message);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
        <div className="flex items-center gap-3 min-w-0">
          <Button variant="ghost" size="icon" className="shrink-0" onClick={() => navigate("/admin/dashboard")}>
            <ArrowLeft className="h-5 w-5" />
          </Button>
          <h1 className="text-xl sm:text-2xl font-bold flex items-center gap-2 truncate">
            <Building className="h-5 w-5 sm:h-6 sm:w-6 text-primary shrink-0" />
            <span className="truncate">Manage Accommodation ({items.length})</span>
          </h1>
        </div>
        {!isFormOpen && (
          <Button onClick={openAdd} className="gap-2 w-full sm:w-auto shrink-0">
            <Plus className="h-4 w-4" />
            Add Accommodation
          </Button>
        )}
      </div>

      {isFormOpen ? (
        <Card>
          <CardHeader>
            <CardTitle>{editingId ? "Edit Accommodation" : "Add Accommodation"}</CardTitle>
          </CardHeader>
          <CardContent>
            <form onSubmit={handleSave} className="space-y-4">
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div className="space-y-2">
                  <Label>Name</Label>
                  <Input
                    value={form.name}
                    onChange={(e) => setForm({ ...form, name: e.target.value })}
                    required
                  />
                </div>
                <div className="space-y-2">
                  <Label>Type</Label>
                  <select
                    className="w-full h-10 rounded-md border border-input bg-background px-3 text-sm"
                    value={form.type}
                    onChange={(e) => setForm({ ...form, type: e.target.value })}
                  >
                    <option value="Participants Accommodation">Participants Accommodation</option>
                    <option value="Managers Accommodation">Managers Accommodation</option>
                  </select>
                </div>
              </div>
              <div className="space-y-2">
                <Label>Address</Label>
                <Input
                  value={form.address}
                  onChange={(e) => setForm({ ...form, address: e.target.value })}
                />
              </div>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div className="space-y-2">
                  <Label>Distance / Landmark</Label>
                  <Input
                    value={form.distance}
                    onChange={(e) => setForm({ ...form, distance: e.target.value })}
                  />
                </div>
                <div className="space-y-2">
                  <Label>Contact</Label>
                  <Input
                    value={form.contact}
                    onChange={(e) => setForm({ ...form, contact: e.target.value })}
                  />
                </div>
              </div>
              <div className="space-y-2">
                <Label>Upload Image</Label>
                <Input
                  type="file"
                  accept="image/*"
                  onChange={(e) => {
                    const file = e.target.files?.[0];
                    if (!file) return;
                    const reader = new FileReader();
                    reader.onload = () => {
                      if (typeof reader.result === "string") {
                        setForm((prev) => ({ ...prev, image: reader.result as string }));
                      }
                    };
                    reader.readAsDataURL(file);
                  }}
                />
                {form.image && (
                  <img
                    key={form.image}
                    src={form.image}
                    alt="Preview"
                    onError={(e) => {
                      e.currentTarget.style.display = "none";
                    }}
                    className="h-24 w-40 object-cover rounded-md border"
                  />
                )}
              </div>
              <div className="flex gap-2 pt-2">
                <Button type="button" variant="outline" onClick={() => setIsFormOpen(false)}>
                  Cancel
                </Button>
                <Button type="submit">Save</Button>
              </div>
            </form>
          </CardContent>
        </Card>
      ) : (
        <div className="grid gap-3">
          {items.map((acc) => (
            <Card key={acc.id} className="p-4 flex items-center justify-between">
              <div>
                <p className="font-semibold">{acc.name}</p>
                <p className="text-xs text-muted-foreground">
                  {acc.type} • {acc.address}
                </p>
              </div>
              <div className="flex items-center gap-1">
                <Button variant="ghost" size="icon" onClick={() => openEdit(acc)}>
                  <Pencil className="h-4 w-4" />
                </Button>
                <Button
                  variant="ghost"
                  size="icon"
                  className="text-destructive"
                  onClick={() => handleDelete(acc.id)}
                >
                  <Trash2 className="h-4 w-4" />
                </Button>
              </div>
            </Card>
          ))}
          {items.length === 0 && (
            <p className="text-sm text-muted-foreground">
              No custom local accommodations yet. Click &quot;Add Accommodation&quot; to add one.
            </p>
          )}
        </div>
      )}
    </div>
  );
}
