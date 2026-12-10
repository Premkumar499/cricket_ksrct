import { useState } from "react";
import { useData } from "@/context/data-context";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { MessageSquare, CheckCircle2, Trash2 } from "lucide-react";
import { toast } from "sonner";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";

export default function ManageFeedback() {
  const { feedback, triageFeedback, deleteFeedback } = useData();
  const [pendingIds, setPendingIds] = useState<Set<string>>(new Set());
  const [deleteTargetId, setDeleteTargetId] = useState<string | null>(null);

  const handleDelete = async (id: string) => {
    if (pendingIds.has(id)) return;
    setPendingIds((prev) => new Set(prev).add(id));
    try {
      await deleteFeedback(id);
      toast.success("Feedback deleted");
    } catch (err: unknown) {
      if (!(err instanceof Error && err.name === "AbortError")) {
        toast.error((err instanceof Error ? err.message : undefined) || "Failed to delete feedback", { id: `feedback-del-${id}` });
      }
    } finally {
      setPendingIds((prev) => {
        const next = new Set(prev);
        next.delete(id);
        return next;
      });
    }
  };

  const handleStatus = async (id: string, status: string) => {
    if (pendingIds.has(id)) return;
    setPendingIds((prev) => new Set(prev).add(id));
    try {
      await triageFeedback(id, status);
      toast.success(`Feedback marked as ${status}`);
    } catch (err: unknown) {
      if (!(err instanceof Error && err.name === "AbortError")) {
        toast.error((err instanceof Error ? err.message : undefined) || "Failed to update status", { id: `feedback-err-${id}` });
      }
    } finally {
      setPendingIds((prev) => {
        const next = new Set(prev);
        next.delete(id);
        return next;
      });
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-3xl font-bold tracking-tight">Feedback & Support</h2>
          <p className="text-muted-foreground">View and resolve participant inquiries.</p>
        </div>
      </div>

      <Card>
        <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
          <CardTitle className="text-sm font-medium">
            Total Submissions: {feedback.length}
          </CardTitle>
          <MessageSquare className="h-4 w-4 text-muted-foreground" />
        </CardHeader>
        <CardContent>
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead className="w-[140px]">Date</TableHead>
                <TableHead className="w-[150px]">Name</TableHead>
                <TableHead className="w-[120px]">Role</TableHead>
                <TableHead>Message</TableHead>
                <TableHead className="w-[110px]">Status</TableHead>
                <TableHead className="text-right w-[120px]">Action</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {feedback.length === 0 ? (
                <TableRow>
                  <TableCell colSpan={6} className="text-center py-8 text-muted-foreground">
                    No feedback received yet.
                  </TableCell>
                </TableRow>
              ) : (
                feedback.map((item) => (
                  <TableRow key={item.id}>
                    <TableCell className="font-medium text-xs text-muted-foreground">
                      {item.created_at ? new Date(item.created_at).toLocaleString() : "—"}
                    </TableCell>
                    <TableCell className="font-medium">{item.name}</TableCell>
                    <TableCell>
                      <Badge variant="secondary">{item.role}</Badge>
                    </TableCell>
                    <TableCell className="max-w-md whitespace-pre-wrap">{item.message}</TableCell>
                    <TableCell>
                      <Badge variant={item.status === "RESOLVED" ? "default" : "outline"}>
                        {item.status || "NEW"}
                      </Badge>
                    </TableCell>
                    <TableCell className="text-right">
                      <div className="flex items-center justify-end gap-1.5">
                        {item.status !== "RESOLVED" ? (
                          <Button
                            variant="outline"
                            size="sm"
                            disabled={pendingIds.has(item.id)}
                            onClick={() => handleStatus(item.id, "RESOLVED")}
                          >
                            <CheckCircle2 className="h-3.5 w-3.5 mr-1" />
                            {pendingIds.has(item.id) ? "Updating..." : "Resolve"}
                          </Button>
                        ) : (
                          <Button
                            variant="ghost"
                            size="sm"
                            disabled={pendingIds.has(item.id)}
                            onClick={() => handleStatus(item.id, "NEW")}
                          >
                            {pendingIds.has(item.id) ? "Updating..." : "Unresolve"}
                          </Button>
                        )}
                        <Button
                          variant="destructive"
                          size="icon"
                          className="h-8 w-8"
                          disabled={pendingIds.has(item.id)}
                          onClick={() => setDeleteTargetId(item.id)}
                          aria-label="Delete feedback"
                          title="Delete feedback"
                        >
                          <Trash2 className="h-3.5 w-3.5" />
                        </Button>
                      </div>
                    </TableCell>
                  </TableRow>
                ))
              )}
            </TableBody>
          </Table>
        </CardContent>
      </Card>

      <AlertDialog open={Boolean(deleteTargetId)} onOpenChange={(open) => !open && setDeleteTargetId(null)}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Delete Feedback</AlertDialogTitle>
            <AlertDialogDescription>
              Are you sure you want to delete this feedback? This action cannot be undone.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Cancel</AlertDialogCancel>
            <AlertDialogAction
              className="bg-destructive text-destructive-foreground hover:bg-destructive/90"
              onClick={() => {
                if (deleteTargetId) {
                  handleDelete(deleteTargetId);
                  setDeleteTargetId(null);
                }
              }}
            >
              Delete
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  );
}
