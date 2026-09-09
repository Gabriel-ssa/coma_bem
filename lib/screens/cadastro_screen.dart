import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:io';
import '../database/database_helper.dart';
import '../components/campo_formulario_customizado.dart';

class CadastroScreen extends StatefulWidget {
  @override
  _CadastroScreenState createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _culinariaController = TextEditingController();
  final TextEditingController _nomePratoController = TextEditingController();
  final TextEditingController _rankingController = TextEditingController();
  final TextEditingController _recomendacoesController = TextEditingController();

  File? _fotoPrato;

  String _latitude = '';
  String _longitude = '';

  final ImagePicker _picker = ImagePicker();

  Future<void> _tirarFoto() async {
    final XFile? fotoCapturada = await _picker.pickImage(source: ImageSource.camera);

    if (fotoCapturada != null) {
      setState(() {
        _fotoPrato = File(fotoCapturada.path);
      });
    }
  }

  Future<void> _pegarLocalizacao() async {
    Position posicao = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);

    setState(() {
      _latitude = posicao.latitude.toString();
      _longitude = posicao.longitude.toString();
    });
  }

  Future<void> _salvarCadastro() async {
    final banco = DatabaseHelper();
    final idRestaurante = await banco.inserirRestaurante({
      'res_nm_restaurante': _nomeController.text,
      'res_ds_tipo_culinaria': _culinariaController.text,
      'res_nu_latitude': _latitude,
      'res_nu_longitude': _longitude,
    });

    await banco.inserirDados('prato', {
      'pra_nm_prato': _nomePratoController.text,
      'pra_im_foto': _fotoPrato?.path,
      'pra_id_restaurante': idRestaurante,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Novo Cadastro'), backgroundColor: Colors.orange),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            CampoFormularioCustomizado(
              titulo: 'Nome do Restaurante',
              controlador: _nomeController,
            ),
            SizedBox(height: 15),

            CampoFormularioCustomizado(
              titulo: 'Tipo de Culinária',
              controlador: _culinariaController,
            ),
            SizedBox(height: 15),

            CampoFormularioCustomizado(
              titulo: 'Nome do Prato',
              controlador: _nomePratoController,
            ),
            SizedBox(height: 15),

            CampoFormularioCustomizado(
              titulo: 'Ranking (1 a 5)',
              controlador: _rankingController,
              tipoTeclado: TextInputType.number,
            ),
            SizedBox(height: 15),

            TextField(
              controller: _recomendacoesController,
              decoration: InputDecoration(labelText: 'Recomendações', border: OutlineInputBorder()),
            ),
            SizedBox(height: 20),

            Text('Foto do Prato:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 10),

            Container(
              height: 200,
              width: double.infinity,
              color: Colors.grey[300],
              child: _fotoPrato != null
                  ? Image.file(_fotoPrato!, fit: BoxFit.cover)
                  : Center(child: Text('Nenhuma foto selecionada')),
            ),
            SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: _tirarFoto,
              icon: Icon(Icons.camera_alt),
              label: Text('Tirar Foto do Prato'),
            ),

            SizedBox(height: 30),

            ElevatedButton(
              onPressed: _pegarLocalizacao,
              child: Text('Obter Localização'),
            ),
            SizedBox(height: 10),
            Text('Latitude: $_latitude'),
            Text('Longitude: $_longitude'),

            SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _salvarCadastro,
                child: Text('Salvar Cadastro', style: TextStyle(fontSize: 18)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              ),
            ),
          ],
        ),
      ),
    );
  }
}