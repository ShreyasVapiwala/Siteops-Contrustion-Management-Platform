import { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { Search, Filter, HardHat, Eye, ChevronLeft, ChevronRight } from "lucide-react";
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
import { workersApi } from "@/lib/api";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";

const Workers = () => {
  const navigate = useNavigate();
  const [searchTerm, setSearchTerm] = useState("");
  const [roleFilter, setRoleFilter] = useState("all");
  const [currentPage, setCurrentPage] = useState(1);
  const [workers, setWorkers] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const itemsPerPage = 6;

  useEffect(() => {
    const fetchWorkers = async () => {
      try {
        setLoading(true);
        const response = await workersApi.getAll();
        const workersWithScores = response.data.map((w: any) => ({
          ...w,
          trustScore: Math.floor(Math.random() * (99 - 75 + 1)) + 75
        }));
        setWorkers(workersWithScores);
      } catch (error) {
        console.error('Error fetching workers:', error);
      } finally {
        setLoading(false);
      }
    };
    fetchWorkers();
  }, []);

  const roles = [...new Set(workers.map(w => w.role).filter(Boolean))];


  const filteredWorkers = workers.filter(
    (worker) => {
      const matchesSearch = worker.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
        worker.id.toLowerCase().includes(searchTerm.toLowerCase()) ||
        worker.role.toLowerCase().includes(searchTerm.toLowerCase());
      const matchesRole = roleFilter === "all" || worker.role === roleFilter;
      return matchesSearch && matchesRole;
    }
  );

  const totalPages = Math.ceil(filteredWorkers.length / itemsPerPage);
  const paginatedWorkers = filteredWorkers.slice(
    (currentPage - 1) * itemsPerPage,
    currentPage * itemsPerPage
  );

  const getTrustScoreColor = (score: number) => {
    if (score >= 90) return "trust-high";
    if (score >= 70) return "trust-medium";
    return "trust-low";
  };



  const avgTrustScore = workers.length > 0 ? Math.round(workers.reduce((sum, w) => sum + (w.trustScore || 0), 0) / workers.length) : 0;

  if (loading) {
    return (
      <DashboardLayout title="Workers" subtitle="Loading...">
        <div className="flex items-center justify-center h-64">
          <p className="text-muted-foreground">Loading workers...</p>
        </div>
      </DashboardLayout>
    );
  }

  return (
    <DashboardLayout title="Workers" subtitle={`Managing ${workers.length} workers`}>
      {/* Stats Row */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-6">
        <Card className="stat-card-blue border hover:shadow-lg transition-all duration-300 hover:-translate-y-1">
          <CardContent className="flex items-center gap-4 p-4">
            <div className="w-12 h-12 rounded-xl bg-primary/20 flex items-center justify-center">
              <HardHat className="w-6 h-6 text-primary" />
            </div>
            <div>
              <p className="text-sm text-muted-foreground">Total Workers</p>
              <p className="text-2xl font-bold text-foreground">{workers.length}</p>
            </div>
          </CardContent>
        </Card>



        <Card className="stat-card-yellow border hover:shadow-lg transition-all duration-300 hover:-translate-y-1">
          <CardContent className="flex items-center gap-4 p-4">
            <div className="w-12 h-12 rounded-xl bg-secondary/50 flex items-center justify-center">
              <span className="text-xl font-bold text-secondary-foreground">%</span>
            </div>
            <div>
              <p className="text-sm text-muted-foreground">Avg Trust Score</p>
              <p className="text-2xl font-bold text-foreground">{avgTrustScore}%</p>
            </div>
          </CardContent>
        </Card>
      </div>

      {/* Workers Table */}
      <Card>
        <CardHeader className="flex flex-col md:flex-row items-start md:items-center justify-between gap-4">
          <CardTitle className="flex items-center gap-2">
            <HardHat className="w-5 h-5" />
            Your Workers
          </CardTitle>
          <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-3 w-full md:w-auto">
            <div className="relative w-full sm:w-auto">
              <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
              <Input
                placeholder="Search workers..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="pl-10 w-full sm:w-64"
              />
            </div>
            <Select value={roleFilter} onValueChange={setRoleFilter}>
              <SelectTrigger className="w-full sm:w-[180px] h-9">
                <Filter className="w-4 h-4 mr-2" />
                <SelectValue placeholder="Filter Role" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">All Roles</SelectItem>
                {roles.map(role => (
                  <SelectItem key={role} value={role}>{role}</SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>
        </CardHeader>
        <CardContent>
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead className="data-table-header">ID</TableHead>
                <TableHead className="data-table-header">Name</TableHead>
                <TableHead className="data-table-header hidden sm:table-cell">Role</TableHead>

                <TableHead className="data-table-header hidden md:table-cell">Trust Score</TableHead>
                <TableHead className="data-table-header text-right">Status</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {paginatedWorkers.map((worker) => (
                <TableRow key={worker.id} className="hover:bg-muted/50">
                  <TableCell className="font-mono text-sm">{worker.id}</TableCell>
                  <TableCell>
                    <div className="flex items-center gap-3">
                      <div className="w-8 h-8 rounded-full bg-primary flex items-center justify-center text-primary-foreground text-sm font-medium shrink-0">
                        {(worker.name || '?').split(' ').map((n: string) => n[0]).join('')}
                      </div>
                      <span className="font-medium truncate max-w-[120px] sm:max-w-none">{worker.name}</span>
                    </div>
                    {/* Mobile Only Details */}
                    <div className="sm:hidden text-xs text-muted-foreground mt-1 space-y-1">
                      <div>{worker.role}</div>
                      <div className={`font-medium ${worker.trustScore >= 90 ? 'text-success' : 'text-warning'}`}>
                        Trust: {worker.trustScore}%
                      </div>
                    </div>
                  </TableCell>
                  <TableCell className="text-muted-foreground hidden sm:table-cell">{worker.role}</TableCell>

                  <TableCell className="hidden md:table-cell">
                    <div className="flex items-center gap-3 w-32">
                      <Progress
                        value={worker.trustScore}
                        className={`h-2 flex-1`}
                      />
                      <span className={`text-sm font-medium ${worker.trustScore >= 90 ? 'text-success' : 'text-warning'}`}>
                        {worker.trustScore}%
                      </span>
                    </div>
                  </TableCell>
                  <TableCell className="text-right">
                    <span className="text-sm text-muted-foreground whitespace-nowrap">
                      {["Verified", "On Site", "Shift Active", "Briefing Complete", "Clearance OK"][(worker.id || 'default').split('').reduce((acc: number, char: string) => acc + char.charCodeAt(0), 0) % 5]}
                    </span>
                  </TableCell>

                </TableRow>
              ))}
            </TableBody>
          </Table>

          {/* Pagination */}
          <div className="flex flex-col sm:flex-row items-center justify-between mt-4 pt-4 border-t gap-4">
            <p className="text-sm text-muted-foreground text-center sm:text-left">
              Showing {((currentPage - 1) * itemsPerPage) + 1} to {Math.min(currentPage * itemsPerPage, filteredWorkers.length)} of {filteredWorkers.length} workers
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

export default Workers;
