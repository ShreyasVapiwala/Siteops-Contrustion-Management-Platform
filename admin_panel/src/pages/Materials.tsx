import { useState, useEffect } from "react";
import { Search, Filter, Package, Plus, DollarSign, FileDown, ChevronLeft, ChevronRight } from "lucide-react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Badge } from "@/components/ui/badge";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import DashboardLayout from "@/components/layout/DashboardLayout";
import { materialsApi } from "@/lib/api";

const Materials = () => {
  const [searchTerm, setSearchTerm] = useState("");
  const [valueFilter, setValueFilter] = useState("all");
  const [currentPage, setCurrentPage] = useState(1);
  const [materials, setMaterials] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const itemsPerPage = 6;

  useEffect(() => {
    const fetchMaterials = async () => {
      try {
        setLoading(true);
        const response = await materialsApi.getAll();
        setMaterials(response.data);
      } catch (error) {
        console.error('Error fetching materials:', error);
      } finally {
        setLoading(false);
      }
    };
    fetchMaterials();
  }, []);

  const filteredMaterials = materials.filter((material) => {
    const matchesSearch = material.mname?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      material.use?.toLowerCase().includes(searchTerm.toLowerCase());

    let matchesValue = true;
    const totalValue = (material.quantity || 0) * (material.mprice || 0);

    if (valueFilter === "low") {
      matchesValue = totalValue < 1000;
    } else if (valueFilter === "medium") {
      matchesValue = totalValue >= 1000 && totalValue < 10000;
    } else if (valueFilter === "high") {
      matchesValue = totalValue >= 10000;
    }

    return matchesSearch && matchesValue;
  });

  const totalPages = Math.ceil(filteredMaterials.length / itemsPerPage);
  const paginatedMaterials = filteredMaterials.slice(
    (currentPage - 1) * itemsPerPage,
    currentPage * itemsPerPage
  );



  const totalValue = materials.reduce((sum, m) => sum + ((m.quantity || 0) * (m.mprice || 0)), 0);

  const handleExportCSV = () => {
    // Define headers
    const headers = ["ID", "Name", "Use", "Quantity", "Unit Price", "Total Value"];

    // Convert data to CSV format
    const csvContent = [
      headers.join(","),
      ...materials.map(m => [
        m.mid,
        `"${(m.mname || '').replace(/"/g, '""')}"`, // Escape quotes
        m.use || '',
        m.quantity || 0,
        m.mprice || 0,
        ((m.quantity || 0) * (m.mprice || 0)).toFixed(2)
      ].join(","))
    ].join("\n");

    // Create Blob and download
    const blob = new Blob([csvContent], { type: "text/csv;charset=utf-8;" });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.setAttribute("href", url);
    link.setAttribute("download", "materials_inventory.csv");
    link.style.visibility = 'hidden';
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  if (loading) {
    return (
      <DashboardLayout title="Material Data Inventory" subtitle="Loading...">
        <div className="flex items-center justify-center h-64">
          <p className="text-muted-foreground">Loading materials...</p>
        </div>
      </DashboardLayout>
    );
  }

  return (
    <DashboardLayout title="Material Data Inventory" subtitle="Construction materials management">
      {/* Stats Row */}
      <div className="grid grid-cols-1 md:grid-cols-1 gap-4 mb-6">
        <Card className="stat-card-green border">
          <CardContent className="flex items-center gap-4 p-4">
            <div className="w-12 h-12 rounded-xl bg-success/20 flex items-center justify-center">
              <DollarSign className="w-6 h-6 text-success" />
            </div>
            <div>
              <p className="text-sm text-muted-foreground">Total Value</p>
              <p className="text-2xl font-bold text-foreground">
                ₹{totalValue.toLocaleString('en-US', { minimumFractionDigits: 2 })}
              </p>
            </div>
          </CardContent>
        </Card>


      </div>

      {/* Materials Table */}
      <Card>
        <CardHeader className="flex flex-col md:flex-row items-start md:items-center justify-between gap-4">
          <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-4 w-full md:w-auto">
            <Select value={valueFilter} onValueChange={setValueFilter}>
              <SelectTrigger className="w-full sm:w-56">
                <DollarSign className="w-4 h-4 mr-2" />
                <SelectValue placeholder="Filter By Value" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">All Values</SelectItem>
                <SelectItem value="low">Low Value (&lt; ₹1k)</SelectItem>
                <SelectItem value="medium">Medium Value (₹1k - ₹10k)</SelectItem>
                <SelectItem value="high">High Value (&gt; ₹10k)</SelectItem>
              </SelectContent>
            </Select>
            <div className="flex items-center gap-2 hidden">
              <Button variant="outline" size="sm">
                Sort by Name
              </Button>
            </div>
          </div>
          <div className="flex items-center gap-3 w-full md:w-auto">
            <Button variant="link" className="text-primary hover:scale-105 transition-transform flex-1 md:flex-none" onClick={handleExportCSV}>
              <FileDown className="w-4 h-4 mr-2" />
              Export
            </Button>
            <Button variant="default" className="flex-1 md:flex-none">
              <Plus className="w-4 h-4 mr-2" />
              Add Material
            </Button>
          </div>
        </CardHeader>
        <CardContent>
          <div className="mb-4">
            <div className="relative">
              <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
              <Input
                placeholder="Search materials..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="pl-10 w-full"
              />
            </div>
          </div>

          <Table>
            <TableHeader>
              <TableRow>
                <TableHead className="data-table-header">Material</TableHead>
                <TableHead className="data-table-header">Quantity</TableHead>
                <TableHead className="data-table-header hidden sm:table-cell">Unit Price</TableHead>
                <TableHead className="data-table-header text-right">Total Value</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {paginatedMaterials.map((material) => (
                <TableRow key={material.mid} className="hover:bg-muted/50">
                  <TableCell className="font-medium">
                    <div className="truncate max-w-[100px] sm:max-w-none" title={material.mname}>
                      {material.mname}
                    </div>
                  </TableCell>
                  <TableCell className="font-medium">{(material.quantity || 0).toLocaleString()}</TableCell>
                  <TableCell className="font-medium hidden sm:table-cell">
                    ₹{(material.mprice || 0).toLocaleString('en-US', { minimumFractionDigits: 2 })}
                  </TableCell>
                  <TableCell className="text-right font-medium">
                    ₹{((material.quantity || 0) * (material.mprice || 0)).toLocaleString('en-US', { minimumFractionDigits: 2 })}
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>

          {/* Pagination */}
          <div className="flex flex-col sm:flex-row items-center justify-between mt-4 pt-4 border-t gap-4">
            <p className="text-sm text-muted-foreground text-center sm:text-left">
              Showing {((currentPage - 1) * itemsPerPage) + 1} to {Math.min(currentPage * itemsPerPage, filteredMaterials.length)} of {filteredMaterials.length} materials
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
              {Array.from({ length: Math.min(totalPages, 5) }, (_, i) => (
                <Button
                  key={i + 1}
                  variant={currentPage === i + 1 ? "default" : "outline"}
                  size="sm"
                  onClick={() => setCurrentPage(i + 1)}
                >
                  {i + 1}
                </Button>
              ))}
              {totalPages > 5 && (
                <>
                  <span className="text-muted-foreground">...</span>
                  <Button
                    variant={currentPage === totalPages ? "default" : "outline"}
                    size="sm"
                    onClick={() => setCurrentPage(totalPages)}
                  >
                    {totalPages}
                  </Button>
                </>
              )}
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

export default Materials;
