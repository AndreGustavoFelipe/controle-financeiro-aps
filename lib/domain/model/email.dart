final _formatoDeEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String normalizarEmail(final String email) =>
    email.replaceAll(RegExp(r'\s'), '').toLowerCase();

bool emailTemFormato(final String email) => _formatoDeEmail.hasMatch(email);
