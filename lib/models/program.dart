class Program {
  final String id;
  final String programa;
  final String texto2;
  final String imagen;

  Program({
    required this.id,
    required this.programa,
    required this.texto2,
    required this.imagen,
  });

  factory Program.fromJson(Map<String, dynamic> json) {
    return Program(
      id: json['id'],
      programa: json['programa'],
      texto2: json['texto2'],
      imagen: json['imagen'],
    );
  }
}