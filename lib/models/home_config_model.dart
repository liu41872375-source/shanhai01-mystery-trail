// 首页配置模型
class HomeConfigModel {
  final String id;
  final String bannerImageUrl;
  final String? bannerVideoUrl;
  final List<ClickableArea> clickableAreas; // 可点击区域
  final String projectIntro; // 项目介绍
  final List<FeaturedScript> featuredScripts; // 精选剧本
  final List<RedeemProduct> redeemProducts; // 兑换产品
  
  HomeConfigModel({
    required this.id,
    required this.bannerImageUrl,
    this.bannerVideoUrl,
    this.clickableAreas = const [],
    required this.projectIntro,
    this.featuredScripts = const [],
    this.redeemProducts = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bannerImageUrl': bannerImageUrl,
      'bannerVideoUrl': bannerVideoUrl,
      'clickableAreas': clickableAreas.map((a) => a.toMap()).toList(),
      'projectIntro': projectIntro,
      'featuredScripts': featuredScripts.map((s) => s.toMap()).toList(),
      'redeemProducts': redeemProducts.map((p) => p.toMap()).toList(),
    };
  }

  factory HomeConfigModel.fromMap(Map<String, dynamic> map) {
    return HomeConfigModel(
      id: map['id'] as String,
      bannerImageUrl: map['bannerImageUrl'] as String,
      bannerVideoUrl: map['bannerVideoUrl'] as String?,
      clickableAreas: (map['clickableAreas'] as List?)
          ?.map((a) => ClickableArea.fromMap(a as Map<String, dynamic>))
          .toList() ?? [],
      projectIntro: map['projectIntro'] as String,
      featuredScripts: (map['featuredScripts'] as List?)
          ?.map((s) => FeaturedScript.fromMap(s as Map<String, dynamic>))
          .toList() ?? [],
      redeemProducts: (map['redeemProducts'] as List?)
          ?.map((p) => RedeemProduct.fromMap(p as Map<String, dynamic>))
          .toList() ?? [],
    );
  }
}

// 可点击区域
class ClickableArea {
  final String id;
  final double x; // 相对位置 0-1
  final double y;
  final double width;
  final double height;
  final String action; // 'script', 'product', 'link'
  final String targetId; // 目标ID或URL
  final String? label;
  
  ClickableArea({
    required this.id,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.action,
    required this.targetId,
    this.label,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'action': action,
      'targetId': targetId,
      'label': label,
    };
  }

  factory ClickableArea.fromMap(Map<String, dynamic> map) {
    return ClickableArea(
      id: map['id'] as String,
      x: (map['x'] as num).toDouble(),
      y: (map['y'] as num).toDouble(),
      width: (map['width'] as num).toDouble(),
      height: (map['height'] as num).toDouble(),
      action: map['action'] as String,
      targetId: map['targetId'] as String,
      label: map['label'] as String?,
    );
  }
}

// 精选剧本
class FeaturedScript {
  final String scriptId;
  final String coverImageUrl;
  final String videoUrl;
  final int displayOrder;
  
  FeaturedScript({
    required this.scriptId,
    required this.coverImageUrl,
    required this.videoUrl,
    required this.displayOrder,
  });

  Map<String, dynamic> toMap() {
    return {
      'scriptId': scriptId,
      'coverImageUrl': coverImageUrl,
      'videoUrl': videoUrl,
      'displayOrder': displayOrder,
    };
  }

  factory FeaturedScript.fromMap(Map<String, dynamic> map) {
    return FeaturedScript(
      scriptId: map['scriptId'] as String,
      coverImageUrl: map['coverImageUrl'] as String,
      videoUrl: map['videoUrl'] as String,
      displayOrder: map['displayOrder'] as int,
    );
  }
}

// 兑换产品
class RedeemProduct {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final int pointsCost;
  final int stock;
  final bool isAvailable;
  
  RedeemProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.pointsCost,
    required this.stock,
    this.isAvailable = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'pointsCost': pointsCost,
      'stock': stock,
      'isAvailable': isAvailable,
    };
  }

  factory RedeemProduct.fromMap(Map<String, dynamic> map) {
    return RedeemProduct(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      imageUrl: map['imageUrl'] as String,
      pointsCost: map['pointsCost'] as int,
      stock: map['stock'] as int,
      isAvailable: map['isAvailable'] as bool? ?? true,
    );
  }
}
