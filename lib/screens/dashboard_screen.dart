import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/denuncia_model.dart';
import '../services/firestore_service.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FirestoreService _service = FirestoreService();
  String _searchQuery = "";

  
  final Color _primaryColor = const Color(0xFF2C3E50); 
  final Color _accentColor = const Color(0xFF3498DB); 
  final Color _bgColor = const Color(0xFFF4F6F9);      

  @override
  Widget build(BuildContext context) {

    bool isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.admin_panel_settings_outlined, color: _primaryColor),
            SizedBox(width: 10),
            Text('PNL - Gestión Ciudadana', style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0, 
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1.0),
          child: Container(color: Colors.grey[200], height: 1.0),
        ),
        actions: [

           CircleAvatar(backgroundColor: _primaryColor, child: Text("AD", style: TextStyle(color: Colors.white))),
           SizedBox(width: 20),
        ],
        iconTheme: IconThemeData(color: _primaryColor),
      ),

      floatingActionButton: isMobile 
          ? FloatingActionButton(
              backgroundColor: _accentColor,
              child: Icon(Icons.add),
              onPressed: () => _mostrarFormulario(context, null),
            ) 
          : null,
      body: Row(
        children: [
      
          if (!isMobile)
            Container(
              width: 260,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(right: BorderSide(color: Colors.grey[200]!)),
              ),
              child: Column(
                children: [
                  SizedBox(height: 30),
                  _buildMenuItem(Icons.dashboard_outlined, "Escritorio", false),
                  _buildMenuItem(Icons.assignment_outlined, "Denuncias", true),
                  _buildMenuItem(Icons.people_outline, "Ciudadanos", false),
                  Spacer(),
                  _buildMenuItem(Icons.logout, "Cerrar Sesión", false),
                  SizedBox(height: 30),
                ],
              ),
            ),

 
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
           
                  _buildHeader(isMobile),
                  
                  SizedBox(height: 20),
                  
                 
                  Expanded(
                    child: StreamBuilder<List<Denuncia>>(
                      stream: _service.getDenuncias(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) return Center(child: Text('Error al cargar datos'));
                        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

                        var denuncias = snapshot.data!.where((d) {
                          return d.titulo.toLowerCase().contains(_searchQuery) ||
                                 d.ciudadano.toLowerCase().contains(_searchQuery);
                        }).toList();

                        if (denuncias.isEmpty) return _buildEmptyState();

                   
                        return GridView.builder(
                          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 400, 
                            childAspectRatio: 1.4,  
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20,
                          ),
                          itemCount: denuncias.length,
                          itemBuilder: (context, index) {
                            return _buildDenunciaCard(denuncias[index]);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildHeader(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Denuncias", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: _primaryColor)),
                Text("Gestiona los reportes ciudadanos", style: TextStyle(color: Colors.grey[600])),
              ],
            ),
            if (!isMobile)
              ElevatedButton.icon(
                icon: Icon(Icons.add),
                label: Text("Nueva Denuncia"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accentColor,
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => _mostrarFormulario(context, null),
              )
          ],
        ),
        SizedBox(height: 20),
      
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2))],
          ),
          child: TextField(
            decoration: InputDecoration(
              hintText: "Buscar por título, ciudadano o ID...",
              prefixIcon: Icon(Icons.search, color: Colors.grey),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 15),
            ),
            onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
          ),
        ),
      ],
    );
  }

  Widget _buildDenunciaCard(Denuncia denuncia) {
    Color estadoColor = _getEstadoColor(denuncia.estado);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
         
            Positioned(left: 0, top: 0, bottom: 0, width: 6, child: Container(color: estadoColor)),
            
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 15, 15, 15), 
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
             
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: estadoColor.withOpacity(0.1), borderRadius: BorderRadius.circular(5)),
                        child: Text(denuncia.estado.toUpperCase(), style: TextStyle(color: estadoColor, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                      Text(DateFormat('dd MMM yyyy').format(denuncia.fechaRegistro), style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                  SizedBox(height: 10),
                  
                  // Título
                  Text(denuncia.titulo, 
                    maxLines: 1, 
                    overflow: TextOverflow.ellipsis, 
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _primaryColor)
                  ),
                  SizedBox(height: 5),
                  
               
                  Expanded(
                    child: Text(
                      denuncia.descripcion, 
                      maxLines: 3, 
                      overflow: TextOverflow.ellipsis, 
                      style: TextStyle(color: Colors.grey[700], fontSize: 13)
                    ),
                  ),
                  
                  Divider(),
                  
                 
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                            SizedBox(width: 4),
                            Expanded(child: Text(denuncia.ubicacion, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: Colors.grey[600]))),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          _actionButton(Icons.edit_outlined, Colors.orange, () => _mostrarFormulario(context, denuncia)),
                          SizedBox(width: 8),
                          _actionButton(Icons.delete_outline, Colors.red, () => _confirmarEliminacion(context, denuncia.id!)),
                        ],
                      )
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(6),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, bool isActive) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
        color: isActive ? _accentColor.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(icon, color: isActive ? _accentColor : Colors.grey),
        title: Text(title, style: TextStyle(color: isActive ? _accentColor : Colors.grey[700], fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
        onTap: () {}, // Navegación
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_open, size: 80, color: Colors.grey[300]),
          SizedBox(height: 20),
          Text("No se encontraron denuncias", style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'Pendiente': return Colors.orange;
      case 'En proceso': return Colors.blue;
      case 'Resuelto': return Colors.green;
      default: return Colors.grey;
    }
  }



  void _mostrarFormulario(BuildContext context, Denuncia? denuncia) {

  
    final _formKey = GlobalKey<FormState>();
    final _tituloCtrl = TextEditingController(text: denuncia?.titulo);
    final _descCtrl = TextEditingController(text: denuncia?.descripcion);
    final _ubicaCtrl = TextEditingController(text: denuncia?.ubicacion);
    final _ciudadanoCtrl = TextEditingController(text: denuncia?.ciudadano);
    final _telCtrl = TextEditingController(text: denuncia?.telefono);
    String _estado = denuncia?.estado ?? 'Pendiente';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), // Bordes redondeados
        title: Text(denuncia == null ? "Nueva Denuncia" : "Editar Denuncia"),
        content: Container(
          width: 500,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(controller: _tituloCtrl, decoration: InputDecoration(labelText: "Título", border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? "Requerido" : null),
                  SizedBox(height: 15),
                  TextFormField(controller: _descCtrl, decoration: InputDecoration(labelText: "Descripción", border: OutlineInputBorder()), maxLines: 3),
                  SizedBox(height: 15),
                  Row(children: [
                    Expanded(child: TextFormField(controller: _ubicaCtrl, decoration: InputDecoration(labelText: "Ubicación", border: OutlineInputBorder()))),
                    SizedBox(width: 10),
                    Expanded(child: TextFormField(controller: _ciudadanoCtrl, decoration: InputDecoration(labelText: "Ciudadano", border: OutlineInputBorder()))),
                  ]),
                  SizedBox(height: 15),
                  Row(children: [
                    Expanded(child: DropdownButtonFormField(
                      value: _estado,
                      decoration: InputDecoration(labelText: "Estado", border: OutlineInputBorder()),
                      items: ['Pendiente', 'En proceso', 'Resuelto'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => _estado = v.toString(),
                    )),
                    SizedBox(width: 10),
                    Expanded(child: TextFormField(controller: _telCtrl, decoration: InputDecoration(labelText: "Teléfono", border: OutlineInputBorder()))),
                  ]),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancelar", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _accentColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                final d = Denuncia(
                  id: denuncia?.id,
                  titulo: _tituloCtrl.text,
                  descripcion: _descCtrl.text,
                  ubicacion: _ubicaCtrl.text,
                  estado: _estado,
                  ciudadano: _ciudadanoCtrl.text,
                  telefono: _telCtrl.text,
                  fechaRegistro: denuncia?.fechaRegistro ?? DateTime.now(),
                );
                denuncia == null ? _service.addDenuncia(d) : _service.updateDenuncia(d);
                Navigator.pop(context);
              }
            }, child: Text("Guardar")
          ),
        ],
      ),
    );
  }

  void _confirmarEliminacion(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text("Eliminar Registro"),
        content: Text("¿Estás seguro de que deseas eliminar esta denuncia? Esta acción no se puede deshacer."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancelar")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            onPressed: () {
              _service.deleteDenuncia(id);
              Navigator.pop(context);
            }, child: Text("Eliminar")
          ),
        ],
      ),
    );
  }
}