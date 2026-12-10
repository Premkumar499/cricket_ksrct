import type { AccommodationItem, FoodSpotItem, TransportItem } from "@/types/api";
import { useState } from "react";
import { DeleteConfirmModal } from "@/components/ui/delete-confirm-modal";
import { useData } from "@/context/data-context";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import {
  Dialog,
  DialogContent,
  DialogHeader,
  DialogTitle,
  DialogFooter,
} from "@/components/ui/dialog";
import { Edit, Trash2, Plus } from "lucide-react";
import { toast } from "sonner";

export function AccommodationManager() {
  const { accommodation, saveAccommodation, deleteAccommodation } = useData();
  const [editingItem, setEditingItem] = useState<AccommodationItem | null>(null);
  const [isOpen, setIsOpen] = useState(false);

  const [name, setName] = useState("");
  const [type, setType] = useState("Players Accommodation");
  const [address, setAddress] = useState("");
  const [contact, setContact] = useState("");

  const handleEdit = (item: AccommodationItem) => {
    setEditingItem(item);
    setName(item.name);
    setType(item.type || "");
    setAddress(item.address || "");
    setContact(item.contact || "");
    setIsOpen(true);
  };

  const handleAddNew = () => {
    setEditingItem(null);
    setName("");
    setType("Players Accommodation");
    setAddress("");
    setContact("");
    setIsOpen(true);
  };

  const handleSave = async () => {
    try {
      await saveAccommodation(
        {
          name,
          type,
          address,
          contact,
          distance: editingItem?.distance || "Near Campus",
          facilities: editingItem?.facilities || ["Wi-Fi", "Attached Bathroom", "Hot Water"],
        },
        editingItem?.id
      );
      toast.success(editingItem ? "Updated successfully" : "Added successfully");
      setIsOpen(false);
    } catch (err: unknown) {
      toast.error((err instanceof Error ? err.message : undefined) || "Failed to save accommodation");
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
      await deleteAccommodation(deleteTargetId);
      toast.success("Deleted");
      setDeleteTargetId(null);
    } catch (err: unknown) {
      toast.error((err instanceof Error ? err.message : undefined) || "Failed to delete");
    } finally {
      setIsDeleting(false);
    }
  };

  return (
    <div className="space-y-4">
      <div className="flex justify-between items-center">
        <h3 className="text-lg font-bold">Manage Accommodation</h3>
        <Button size="sm" onClick={handleAddNew}>
          <Plus className="h-4 w-4 mr-2" /> Add New
        </Button>
      </div>
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead>Name</TableHead>
            <TableHead>Type</TableHead>
            <TableHead>Contact</TableHead>
            <TableHead className="text-right">Actions</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {accommodation.map((item) => (
            <TableRow key={item.id}>
              <TableCell className="font-medium">{item.name}</TableCell>
              <TableCell>{item.type}</TableCell>
              <TableCell>{item.contact}</TableCell>
              <TableCell className="text-right flex justify-end gap-2">
                <Button variant="ghost" size="icon" onClick={() => handleEdit(item)}>
                  <Edit className="h-4 w-4" />
                </Button>
                <Button
                  variant="ghost"
                  size="icon"
                  className="text-destructive"
                  onClick={() => handleDelete(item.id)}
                >
                  <Trash2 className="h-4 w-4" />
                </Button>
              </TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>

      <DeleteConfirmModal
        open={Boolean(deleteTargetId)}
        onOpenChange={(open) => !open && setDeleteTargetId(null)}
        onConfirm={confirmDelete}
        title="Delete Accommodation?"
        description="Are you sure you want to delete this accommodation? This action cannot be undone."
        isLoading={isDeleting}
      />

      <Dialog open={isOpen} onOpenChange={setIsOpen}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>{editingItem ? "Edit" : "Add"} Place</DialogTitle>
          </DialogHeader>
          <div className="space-y-3">
            <div>
              <Label>Name</Label>
              <Input value={name} onChange={(e) => setName(e.target.value)} />
            </div>
            <div>
              <Label>Type</Label>
              <Input
                value={type}
                onChange={(e) => setType(e.target.value)}
                placeholder="Players Accommodation / Managers Accommodation"
              />
            </div>
            <div>
              <Label>Address</Label>
              <Textarea value={address} onChange={(e) => setAddress(e.target.value)} />
            </div>
            <div>
              <Label>Contact Info</Label>
              <Input value={contact} onChange={(e) => setContact(e.target.value)} />
            </div>
          </div>
          <DialogFooter>
            <Button onClick={handleSave}>Save</Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}

export function FoodManager() {
  const { foodSpots, saveFoodSpot, deleteFoodSpot } = useData();
  const [editingItem, setEditingItem] = useState<FoodSpotItem | null>(null);
  const [isOpen, setIsOpen] = useState(false);

  const [name, setName] = useState("");
  const [cuisine, setCuisine] = useState("");
  const [distance, setDistance] = useState("");
  const [mapLink, setMapLink] = useState("");

  const handleEdit = (item: FoodSpotItem) => {
    setEditingItem(item);
    setName(item.name || "");
    setCuisine(item.cuisine || "");
    setDistance(item.distance || "");
    setMapLink(item.mapLink || "");
    setIsOpen(true);
  };

  const handleAddNew = () => {
    setEditingItem(null);
    setName("");
    setCuisine("");
    setDistance("Near Venue");
    setMapLink("");
    setIsOpen(true);
  };

  const handleSave = async () => {
    try {
      await saveFoodSpot(
        {
          category: editingItem?.category || "NEARBY_RESTAURANT",
          name,
          cuisine,
          distance,
          type: editingItem?.type || "Restaurant",
          time: editingItem?.time || null,
          cost: editingItem?.cost || null,
          map_link: mapLink || null,
        },
        editingItem?.id
      );
      setIsOpen(false);
      toast.success("Saved");
    } catch (err: unknown) {
      toast.error((err instanceof Error ? err.message : undefined) || "Failed to save food spot");
    }
  };

  const handleDelete = async (id: string) => {
    try {
      await deleteFoodSpot(id);
      toast.success("Deleted");
    } catch (err: unknown) {
      toast.error((err instanceof Error ? err.message : undefined) || "Failed to delete");
    }
  };

  return (
    <div className="space-y-4">
      <div className="flex justify-between items-center">
        <h3 className="text-lg font-bold">Manage Food Spots</h3>
        <Button size="sm" onClick={handleAddNew}>
          <Plus className="h-4 w-4 mr-2" /> Add New
        </Button>
      </div>
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead>Name</TableHead>
            <TableHead>Cuisine / Area</TableHead>
            <TableHead>Venue / Distance</TableHead>
            <TableHead className="text-right">Actions</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {foodSpots.map((item) => (
            <TableRow key={item.id}>
              <TableCell className="font-medium">{item.name}</TableCell>
              <TableCell>{item.cuisine}</TableCell>
              <TableCell>{item.distance}</TableCell>
              <TableCell className="text-right flex justify-end gap-2">
                <Button variant="ghost" size="icon" onClick={() => handleEdit(item)}>
                  <Edit className="h-4 w-4" />
                </Button>
                <Button
                  variant="ghost"
                  size="icon"
                  className="text-destructive"
                  onClick={() => handleDelete(item.id)}
                >
                  <Trash2 className="h-4 w-4" />
                </Button>
              </TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>

      <Dialog open={isOpen} onOpenChange={setIsOpen}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>{editingItem ? "Edit" : "Add"} Food Spot</DialogTitle>
          </DialogHeader>
          <div className="space-y-3">
            <div>
              <Label>Name</Label>
              <Input value={name} onChange={(e) => setName(e.target.value)} />
            </div>
            <div>
              <Label>Cuisine / Area</Label>
              <Input value={cuisine} onChange={(e) => setCuisine(e.target.value)} />
            </div>
            <div>
              <Label>Venue / Distance</Label>
              <Input value={distance} onChange={(e) => setDistance(e.target.value)} />
            </div>
            <div>
              <Label>Google Maps Link (Optional)</Label>
              <Input value={mapLink} onChange={(e) => setMapLink(e.target.value)} />
            </div>
          </div>
          <DialogFooter>
            <Button onClick={handleSave}>Save</Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}

export function TransportManager() {
  const { transport, saveTransport, deleteTransport } = useData();
  const [editingItem, setEditingItem] = useState<TransportItem | null>(null);
  const [isOpen, setIsOpen] = useState(false);
  const [deleteTransportId, setDeleteTransportId] = useState<string | null>(null);
  const [isDeletingTransport, setIsDeletingTransport] = useState(false);

  const [route, setRoute] = useState("");
  const [mode, setMode] = useState("");
  const [contact, setContact] = useState("");

  const handleEdit = (item: TransportItem) => {
    setEditingItem(item);
    setRoute(item.route || item.title || "");
    setMode(item.mode || "");
    setContact(item.contact || "");
    setIsOpen(true);
  };

  const handleAddNew = () => {
    setEditingItem(null);
    setRoute("");
    setMode("College Bus");
    setContact("");
    setIsOpen(true);
  };

  const handleSave = async () => {
    try {
      await saveTransport(
        {
          route,
          description: editingItem?.description || route,
          mode,
          contact,
          timings: editingItem?.timings || ["Available on request"],
        },
        editingItem?.id
      );
      setIsOpen(false);
      toast.success("Saved");
    } catch (err: unknown) {
      toast.error((err instanceof Error ? err.message : undefined) || "Failed to save transport");
    }
  };

  return (
    <div className="space-y-4">
      <div className="flex justify-between items-center">
        <h3 className="text-lg font-bold">Manage Transport</h3>
        <Button size="sm" onClick={handleAddNew}>
          <Plus className="h-4 w-4 mr-2" /> Add New
        </Button>
      </div>
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead>Route</TableHead>
            <TableHead>Mode</TableHead>
            <TableHead>Contact</TableHead>
            <TableHead className="text-right">Actions</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {transport.map((item) => (
            <TableRow key={item.id}>
              <TableCell className="font-medium">{item.route || item.title}</TableCell>
              <TableCell>{item.mode}</TableCell>
              <TableCell>{item.contact}</TableCell>
              <TableCell className="text-right flex justify-end gap-2">
                <Button variant="ghost" size="icon" onClick={() => handleEdit(item)}>
                  <Edit className="h-4 w-4" />
                </Button>
                <Button
                  variant="ghost"
                  size="icon"
                  className="text-destructive"
                  onClick={() => setDeleteTransportId(item.id)}
                >
                  <Trash2 className="h-4 w-4" />
                </Button>
              </TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>
      <DeleteConfirmModal
        open={Boolean(deleteTransportId)}
        onOpenChange={(open) => !open && setDeleteTransportId(null)}
        onConfirm={async () => {
          if (!deleteTransportId) return;
          setIsDeletingTransport(true);
          try {
            await deleteTransport(deleteTransportId);
            toast.success("Deleted");
            setDeleteTransportId(null);
          } finally {
            setIsDeletingTransport(false);
          }
        }}
        title="Delete Transport Route?"
        description="Are you sure you want to delete this transport route? This action cannot be undone."
        isLoading={isDeletingTransport}
      />

      <Dialog open={isOpen} onOpenChange={setIsOpen}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>{editingItem ? "Edit" : "Add"} Transport Route</DialogTitle>
          </DialogHeader>
          <div className="space-y-3">
            <div>
              <Label>Route</Label>
              <Input value={route} onChange={(e) => setRoute(e.target.value)} />
            </div>
            <div>
              <Label>Mode</Label>
              <Input value={mode} onChange={(e) => setMode(e.target.value)} />
            </div>
            <div>
              <Label>Contact</Label>
              <Input value={contact} onChange={(e) => setContact(e.target.value)} />
            </div>
          </div>
          <DialogFooter>
            <Button onClick={handleSave}>Save</Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}
