import { useData } from "@/context/DataContext";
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
import { MessageSquare, CheckCircle2 } from "lucide-react";
import { toast } from "sonner";

export default function ManageFeedback() {
  const { feedback, triageFeedback } = useData();

  const handleStatus = async (id: string, status: string) => {
    try {
      await triageFeedback(id, status);
      toast.success(`Feedback marked as ${status}`);
    } catch (err: any) {
      toast.error(err?.message || "Failed to update status");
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
                feedback.map((item: any) => (
                  <TableRow key={item.id}>
                    <TableCell className="font-medium text-xs text-muted-foreground">
                      {new Date(item.date || item.created_at).toLocaleString()}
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
                      {item.status !== "RESOLVED" ? (
                        <Button
                          variant="outline"
                          size="sm"
                          onClick={() => handleStatus(item.id, "RESOLVED")}
                        >
                          <CheckCircle2 className="h-3.5 w-3.5 mr-1" /> Resolve
                        </Button>
                      ) : (
                        <Button
                          variant="ghost"
                          size="sm"
                          onClick={() => handleStatus(item.id, "NEW")}
                        >
                          Unresolve
                        </Button>
                      )}
                    </TableCell>
                  </TableRow>
                ))
              )}
            </TableBody>
          </Table>
        </CardContent>
      </Card>
    </div>
  );
}
