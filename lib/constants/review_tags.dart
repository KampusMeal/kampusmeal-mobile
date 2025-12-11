class ReviewTags {
  // Positive Tags
  static const String enakBanget = 'Enak Banget';
  static const String hargaTerjangkau = 'Harga Terjangkau';
  static const String porsiBesar = 'Porsi Besar';
  static const String pelayananRamah = 'Pelayanan Ramah';

  // Negative Tags
  static const String kurangBumbu = 'Kurang Bumbu';
  static const String agakMahal = 'Agak Mahal';
  static const String porsiKecil = 'Porsi Kecil';
  static const String lamaPenyajian = 'Lama Penyajian';

  static const List<String> positiveTags = [
    enakBanget,
    hargaTerjangkau,
    porsiBesar,
    pelayananRamah,
  ];

  static const List<String> negativeTags = [
    kurangBumbu,
    agakMahal,
    porsiKecil,
    lamaPenyajian,
  ];

  static const List<String> allTags = [
    ...positiveTags,
    ...negativeTags,
  ];
}
