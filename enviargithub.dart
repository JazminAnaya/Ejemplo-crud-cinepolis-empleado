import 'dart:io';

void main() async {
  print('🚀 --- Agente de Git Interactivo ---');

  // Verificar si Git tiene identidad configurada
  bool identityReady = await checkGitIdentity();
  if (!identityReady) {
    print('⚠️ Identidad de Git no detectada. Vamos a configurarla:');
    stdout.write('📧 Introduce tu email de GitHub: ');
    String? email = stdin.readLineSync();
    stdout.write('👤 Introduce tu nombre de usuario de GitHub: ');
    String? name = stdin.readLineSync();

    if (email != null && name != null) {
      await runCommand('git', ['config', '--global', 'user.email', email]);
      await runCommand('git', ['config', '--global', 'user.name', name]);
      print('✅ Identidad configurada.\n');
    }
  }

  // 1. Preguntar por el link del repositorio
  stdout.write('🔗 Introduce el link del repositorio de GitHub: ');
  String? repoLink = stdin.readLineSync();
  if (repoLink == null || repoLink.isEmpty) return;

  // 2. Preguntar por el mensaje del commit
  stdout.write('💬 Introduce el mensaje del commit: ');
  String? commitMsg = stdin.readLineSync();
  commitMsg = (commitMsg == null || commitMsg.isEmpty) ? 'Initial commit' : commitMsg;

  // 3. Preguntar por la rama
  stdout.write('🌿 Nombre de la rama (Enter para "main"): ');
  String? branch = stdin.readLineSync();
  branch = (branch == null || branch.isEmpty) ? 'main' : branch;

  try {
    await runCommand('git', ['init']);
    await runCommand('git', ['add', '.']);
    await runCommand('git', ['commit', '-m', commitMsg]);
    await runCommand('git', ['branch', '-M', branch]);
    await runCommand('git', ['remote', 'add', 'origin', repoLink]).catchError((_) => null);
    await runCommand('git', ['push', '-u', 'origin', branch]);

    print('\n✅ ¡Todo listo! Proyecto en GitHub.');
  } catch (e) {
    print('\n❌ Error: $e');
  }
}

Future<bool> checkGitIdentity() async {
  final email = await Process.run('git', ['config', 'user.email']);
  final name = await Process.run('git', ['config', 'user.name']);
  return email.stdout.toString().trim().isNotEmpty && 
         name.stdout.toString().trim().isNotEmpty;
}

Future<void> runCommand(String executable, List<String> arguments) async {
  final result = await Process.run(executable, arguments);
  if (result.exitCode != 0) {
    String error = result.stderr.toString();
    if (error.contains('remote origin already exists')) return;
    print('⚠️ Error en: $executable ${arguments.join(' ')}');
    print(error);
    throw Exception('Fallo en comando git');
  }
}