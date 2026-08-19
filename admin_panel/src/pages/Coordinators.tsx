import { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { Search, Filter, Users, Eye, ChevronLeft, ChevronRight } from "lucide-react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Badge } from "@/components/ui/badge";
import { Progress } from "@/components/ui/progress";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import DashboardLayout from "@/components/layout/DashboardLayout";
import { coordinatorsApi } from "@/lib/api";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";

const Coordinators = () => {
  const navigate = useNavigate();
  const [searchTerm, setSearchTerm] = useState("");
  const [currentPage, setCurrentPage] = useState(1);
  const [coordinators, setCoordinators] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const itemsPerPage = 6;

  useEffect(() => {
    const fetchCoordinators = async () => {
      try {
        setLoading(true);
        const response = await coordinatorsApi.getAll();
        const mumbaiSites = ["Kandivali", "Andheri", "Bandra", "Juhu", "Borivali", "Goregaon", "Malad", "Dadar", "Colaba", "Powai", "Vikhroli", "Ghatkopar", "Kurla", "Chembur"];
        const coordinatorsWithSites = response.data.map((c: any) => ({
          ...c,
          siteName: mumbaiSites[Math.floor(Math.random() * mumbaiSites.length)]
        }));
        setCoordinators(coordinatorsWithSites);
      } catch (error) {
        console.error('Error fetching coordinators:', error);
      } finally {
        setLoading(false);
      }
    };
    fetchCoordinators();
  }, []);

  const filteredCoordinators = coordinators.filter(
    (coordinator) => {
      const matchesSearch = coordinator.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
        coordinator.id.toLowerCase().includes(searchTerm.toLowerCase());
      return matchesSearch;
    }
  );

  const totalPages = Math.ceil(filteredCoordinators.length / itemsPerPage);
  const paginatedCoordinators = filteredCoordinators.slice(
    (currentPage - 1) * itemsPerPage,
    currentPage * itemsPerPage
  );



  const activeCount = coordinators.filter(c => c.status === 'active').length;
  const avgTrustScore = coordinators.length > 0 ? Math.round(coordinators.reduce((sum, c) => sum + (c.trustScore || 0), 0) / coordinators.length) : 0;

  if (loading) {
    return (
      <DashboardLayout title="Coordinators" subtitle="Loading...">
        <div className="flex items-center justify-center h-64">
          <p className="text-muted-foreground">Loading coordinators...</p>
        </div>
      </DashboardLayout>
    );
  }

  return (
    <DashboardLayout title="Coordinators" subtitle={`Managing ${coordinators.length} coordinators`}>
      {/* Stats Row */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-6">
        <Card className="stat-card-blue border hover:shadow-lg transition-all duration-300 hover:-translate-y-1">
          <CardContent className="flex items-center gap-4 p-4">
            <div className="w-12 h-12 rounded-xl bg-primary/20 flex items-center justify-center">
              <Users className="w-6 h-6 text-primary" />
            </div>
            <div>
              <p className="text-sm text-muted-foreground">Total Coordinators</p>
              <p className="text-2xl font-bold text-foreground">{coordinators.length}</p>
            </div>
          </CardContent>
        </Card>

      </div>

      {/* Coordinators Table */}
      <Card>
        <CardHeader className="flex flex-col md:flex-row items-start md:items-center justify-between gap-4">
          <CardTitle className="flex items-center gap-2">
            <Users className="w-5 h-5" />
            Supervisor Team
          </CardTitle>
          <div className="flex items-center gap-3 w-full md:w-auto">
            <div className="relative w-full sm:w-auto">
              <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
              <Input
                placeholder="Search coordinators..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="pl-10 w-full sm:w-64"
              />
            </div>
          </div>
        </CardHeader>
        <CardContent>
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead className="data-table-header hidden sm:table-cell">ID</TableHead>
                <TableHead className="data-table-header">Name</TableHead>
                <TableHead className="data-table-header">Site Name</TableHead>
                <TableHead className="data-table-header text-right">Status</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {paginatedCoordinators.map((coordinator) => (
                <TableRow key={coordinator.id} className="hover:bg-muted/50">
                  <TableCell className="font-mono text-sm hidden sm:table-cell">{coordinator.id}</TableCell>
                  <TableCell>
                    <div className="flex items-center gap-3">
                      <div className="w-8 h-8 rounded-full bg-primary flex items-center justify-center text-primary-foreground text-sm font-medium shrink-0">
                        {(coordinator.name || '?').split(' ').map((n: string) => n[0]).join('')}
                      </div>
                      <span className="font-medium truncate max-w-[120px] sm:max-w-none">{coordinator.name}</span>
                    </div>
                  </TableCell>
                  <TableCell className="text-muted-foreground font-medium">
                    {coordinator.siteName}
                  </TableCell>
                  <TableCell className="text-right">
                    <span className="text-sm text-muted-foreground whitespace-nowrap">
                      {["Active", "On Payroll", "Report Submitted", "On Patrol", "Syncing"][(coordinator.id || 'default').split('').reduce((acc: number, char: string) => acc + char.charCodeAt(0), 0) % 5]}
                    </span>
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>

          {/* Pagination */}
          <div className="flex flex-col sm:flex-row items-center justify-between mt-4 pt-4 border-t gap-4">
            <p className="text-sm text-muted-foreground text-center sm:text-left">
              Showing {((currentPage - 1) * itemsPerPage) + 1} to {Math.min(currentPage * itemsPerPage, filteredCoordinators.length)} of {filteredCoordinators.length} coordinators
            </p>
            <div className="flex items-center gap-2">
              <Button
                variant="outline"
                size="sm"
                disabled={currentPage === 1}
                onClick={() => setCurrentPage(p => p - 1)}
              >
                <ChevronLeft className="w-4 h-4" />
              </Button>
              {Array.from({ length: totalPages }, (_, i) => (
                <Button
                  key={i + 1}
                  variant={currentPage === i + 1 ? "default" : "outline"}
                  size="sm"
                  onClick={() => setCurrentPage(i + 1)}
                >
                  {i + 1}
                </Button>
              ))}
              <Button
                variant="outline"
                size="sm"
                disabled={currentPage === totalPages}
                onClick={() => setCurrentPage(p => p + 1)}
              >
                <ChevronRight className="w-4 h-4" />
              </Button>
            </div>
          </div>
        </CardContent>
      </Card>
    </DashboardLayout>
  );
};

export default Coordinators;
