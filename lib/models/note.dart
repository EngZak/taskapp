class Note{
  String? note,id,image;
  Note({this.note,this.id,this.image});
  factory Note.fromJSON(Map<String, dynamic> json) {
    return Note(
      id: json["id"] as String?,
      note: json["note"] as String?,
      image: json["image"] as String?,
    );
  }

  Map<String, dynamic> toJSON() {
    return {"id": id, "note": note, "image": image};
  }
}