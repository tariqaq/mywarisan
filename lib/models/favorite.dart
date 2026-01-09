class FavoriteItem {
  final int? id;
  final String title;
  final String location;
  final String price;
  final String image;

  const FavoriteItem({
    this.id,
    required this.title,
    required this.location,
    required this.price,
    required this.image,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'location': location,
        'price': price,
        'image': image,
      };

  factory FavoriteItem.fromMap(Map<String, dynamic> map) => FavoriteItem(
        id: map['id'] as int?,
        title: map['title'] as String,
        location: map['location'] as String,
        price: map['price'] as String,
        image: map['image'] as String,
      );
}
