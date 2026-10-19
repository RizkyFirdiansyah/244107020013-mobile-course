/// Jenis kegagalan domain yang ramah pengguna.
///
/// Hanya berisi Dart murni (tanpa Flutter/Dio/SQLite) agar bisa dipakai dan
/// diuji di layer `domain`. UI hanya menerima `message`, bukan exception mentah.
sealed class Failure {
  const Failure(this.message);

  final String message;
}

/// Kegagalan dari penyimpanan lokal (SQLite/preferensi).
class LocalFailure extends Failure {
  const LocalFailure(super.message);
}

/// Kegagalan dari jaringan/API.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}
