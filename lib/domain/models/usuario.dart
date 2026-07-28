class Usuario {
  final String id;
  final String nombre;

  const Usuario({required this.id, required this.nombre});
}

const kUsuariosDemo = [
  Usuario(id: 'usuario1', nombre: 'Usuario 1'),
  Usuario(id: 'usuario2', nombre: 'Usuario 2'),
  Usuario(id: 'usuario3', nombre: 'Usuario 3'),
];
