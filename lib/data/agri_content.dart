class AgriCategory {
  const AgriCategory({
    required this.title,
    required this.imagePath,
    required this.description,
  });

  final String title;
  final String imagePath;
  final String description;
}

class HomeArticle {
  const HomeArticle({
    required this.title,
    required this.imagePath,
    required this.description,
  });

  final String title;
  final String imagePath;
  final String description;
}

class CatalogSection {
  const CatalogSection({
    required this.title,
    required this.imagePath,
    required this.description,
    required this.kind,
  });

  final String title;
  final String imagePath;
  final String description;
  final CatalogKind kind;
}

enum CatalogKind { goods, inputs, services }

class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.title,
    required this.imagePath,
    this.imageUrl,
    required this.description,
    required this.price,
    required this.quantity,
    required this.location,
  });

  final String id;
  final String title;
  final String imagePath;
  final String? imageUrl;
  final String description;
  final String price;
  final String quantity;
  final String location;
}

class ServiceProvider {
  const ServiceProvider({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.description,
    required this.speciality,
    required this.region,
    required this.isAvailable,
  });

  final String id;
  final String name;
  final String imagePath;
  final String description;
  final String speciality;
  final String region;
  final bool isAvailable;
}

class AppContact {
  const AppContact({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.role,
    required this.status,
  });

  final String id;
  final String name;
  final String imagePath;
  final String role;
  final String status;
}

class PaymentTransaction {
  const PaymentTransaction({
    required this.title,
    required this.date,
    required this.amount,
    required this.colorSeed,
  });

  final String title;
  final String date;
  final String amount;
  final int colorSeed;
}

const lorem =
    'Une fiche agricole claire avec les détails essentiels : disponibilité, localisation, volume, qualité du produit et modalités de livraison.';

const longDescription =
    'Produit agricole sélectionné avec soin, adapté aux besoins des agriculteurs et acheteurs locaux. Les informations de quantité, prix et disponibilité sont indiquées pour faciliter une prise de décision rapide.';

const agriCategories = [
  AgriCategory(
    title: 'Produits',
    imagePath: 'assets/images/pic1.jpg',
    description: lorem,
  ),
  AgriCategory(
    title: 'Services',
    imagePath: 'assets/images/pic2.jpg',
    description: lorem,
  ),
];

const homeArticles = [
  HomeArticle(
    title: 'Solutions Bio',
    imagePath: 'assets/images/home_organic_solutions.jpg',
    description: longDescription,
  ),
  HomeArticle(
    title: 'Agriculture Moderne',
    imagePath: 'assets/images/home_agriculture_farming.jpg',
    description: longDescription,
  ),
];

const catalogSections = [
  CatalogSection(
    title: 'Biens agricoles',
    imagePath: 'assets/images/pic1.jpg',
    description: longDescription,
    kind: CatalogKind.goods,
  ),
  CatalogSection(
    title: 'Services',
    imagePath: 'assets/images/pic2.jpg',
    description:
    'Experts, bureaux d’étude et conseillers disponibles pour accompagner vos projets agricoles.',
    kind: CatalogKind.services,
  ),
  CatalogSection(
    title: 'Intrants agricoles',
    imagePath: 'assets/images/pic3.jpg',
    description:
    'Semences, engrais, produits naturels et fournitures utiles pour optimiser vos cultures.',
    kind: CatalogKind.inputs,
  ),
];

const goodsItems = [
  CatalogItem(
    id: 'goods_1',
    title: 'Poires bio',
    imagePath: 'assets/images/pic4.jpg',
    description: longDescription,
    price: '15 DT',
    quantity: '250 Kg',
    location: 'Ariana',
  ),
  CatalogItem(
    id: 'goods_2',
    title: 'Plants maraîchers',
    imagePath: 'assets/images/pic5.jpg',
    description: longDescription,
    price: '9 DT',
    quantity: '120 unités',
    location: 'Nabeul',
  ),
  CatalogItem(
    id: 'goods_3',
    title: 'Blé tendre',
    imagePath: 'assets/images/home_agriculture_farming.png',
    description: longDescription,
    price: '42 DT',
    quantity: '1 tonne',
    location: 'Béja',
  ),
];

const inputItems = [
  CatalogItem(
    id: 'input_1',
    title: 'Engrais naturel',
    imagePath: 'assets/images/pic1.jpg',
    description: longDescription,
    price: '18 DT',
    quantity: '50 Kg',
    location: 'Sousse',
  ),
  CatalogItem(
    id: 'input_2',
    title: 'Semences certifiées',
    imagePath: 'assets/images/pic2.jpg',
    description: longDescription,
    price: '24 DT',
    quantity: '25 Kg',
    location: 'Kairouan',
  ),
  CatalogItem(
    id: 'input_3',
    title: 'Protection végétale',
    imagePath: 'assets/images/pic3.jpg',
    description: longDescription,
    price: '31 DT',
    quantity: '30 L',
    location: 'Sfax',
  ),
];

const serviceSections = [
  CatalogSection(
    title: 'Ingénieurs',
    imagePath: 'assets/images/pic3.jpg',
    description:
    'Des ingénieurs agronomes disponibles pour diagnostiquer, planifier et optimiser vos cultures.',
    kind: CatalogKind.services,
  ),
  CatalogSection(
    title: 'Bureaux d’étude',
    imagePath: 'assets/images/pic4.jpg',
    description:
    'Accompagnement professionnel pour études, dossiers techniques et projets d’investissement.',
    kind: CatalogKind.services,
  ),
  CatalogSection(
    title: 'Conseillers',
    imagePath: 'assets/images/pic5.jpg',
    description:
    'Conseils terrain, choix des intrants, planning de production et suivi des campagnes.',
    kind: CatalogKind.services,
  ),
];

const engineerProviders = [
  ServiceProvider(
    id: 'eng_1',
    name: 'Alexix',
    imagePath: 'assets/images/avatar.jpg',
    description: 'Ingénieur agronome spécialisé dans les cultures maraîchères.',
    speciality: 'Ingénieur',
    region: 'Tunis',
    isAvailable: true,
  ),
  ServiceProvider(
    id: 'eng_2',
    name: 'Adam',
    imagePath: 'assets/images/avatar.jpg',
    description: 'Consultant terrain pour suivi de production et fertilisation.',
    speciality: 'Agronome',
    region: 'Ariana',
    isAvailable: true,
  ),
  ServiceProvider(
    id: 'eng_3',
    name: 'Steave',
    imagePath: 'assets/images/avatar.jpg',
    description: 'Conseiller agricole pour irrigation et planification.',
    speciality: 'Conseiller',
    region: 'Ben Arous',
    isAvailable: false,
  ),
];

const officeProviders = [
  ServiceProvider(
    id: 'off_1',
    name: 'RCB ETUDE',
    imagePath: 'assets/images/logo.png',
    description: 'Bureau d’étude agricole pour dossiers techniques et plans.',
    speciality: 'Bureau d’étude',
    region: 'Sfax',
    isAvailable: true,
  ),
  ServiceProvider(
    id: 'off_2',
    name: 'Green B',
    imagePath: 'assets/images/logo.png',
    description: 'Études de faisabilité, accompagnement et suivi de projet.',
    speciality: 'Bureau d’étude',
    region: 'Sousse',
    isAvailable: true,
  ),
  ServiceProvider(
    id: 'off_3',
    name: 'A B E',
    imagePath: 'assets/images/logo.png',
    description: 'Solutions agricoles et conseil pour exploitation moderne.',
    speciality: 'Bureau d’étude',
    region: 'Monastir',
    isAvailable: false,
  ),
];

const appContacts = [
  AppContact(
    id: 'eng_1',
    name: 'Alexix',
    imagePath: 'assets/images/avatar.jpg',
    role: 'Ingénieur agronome',
    status: 'active 2m',
  ),
  AppContact(
    id: 'eng_2',
    name: 'Adam',
    imagePath: 'assets/images/avatar.jpg',
    role: 'Consultant agricole',
    status: 'active 8m',
  ),
  AppContact(
    id: 'eng_3',
    name: 'Steave',
    imagePath: 'assets/images/avatar.jpg',
    role: 'Conseiller irrigation',
    status: 'active 15m',
  ),
  AppContact(
    id: 'off_3',
    name: 'Bernard',
    imagePath: 'assets/images/avatar.jpg',
    role: 'Expert projet agricole',
    status: 'hier',
  ),
];

const favoriteItems = [
  CatalogItem(
    id: 'fav_1',
    title: 'Tomates fraîches',
    imagePath: 'assets/images/pic4.jpg',
    description: longDescription,
    price: '12 DT',
    quantity: '180 Kg',
    location: 'Manouba',
  ),
  CatalogItem(
    id: 'fav_2',
    title: 'Blé tendre',
    imagePath: 'assets/images/home_agriculture_farming.png',
    description: longDescription,
    price: '42 DT',
    quantity: '1 tonne',
    location: 'Béja',
  ),
];

const paymentTransactions = [
  PaymentTransaction(
    title: 'Achat produit',
    date: '05 août, 10:00',
    amount: '-554 DT',
    colorSeed: 0xFF74D3F6,
  ),
  PaymentTransaction(
    title: 'Service conseiller',
    date: '12 août, 11:00',
    amount: '-23 DT',
    colorSeed: 0xFFFF7A8A,
  ),
  PaymentTransaction(
    title: 'Livraison agricole',
    date: '13 août, 02:00',
    amount: '-33 DT',
    colorSeed: 0xFF70E06E,
  ),
];