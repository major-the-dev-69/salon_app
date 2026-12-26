// ignore_for_file: unused_import, unused_element

import 'package:get/get.dart';

import '../../../core/config/app_enums.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../../services/models/service_model.dart';
import '../models/service_detail_model.dart';

class ServiceDetailRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<ServiceDetailModel> getServiceDetail(ServiceModel? passed) async {
    // final data = await _api.get('${ApiConstants.salonServices(salonId)}/${passed.id}');
    // return ServiceDetailModel.fromJson(Map<String, dynamic>.from(data as Map));
    await Future<void>.delayed(const Duration(milliseconds: 220));

    final service = passed ??
        const ServiceModel(
          id: 'srv_w1',
          name: 'Royal Layer Cut & Blowout',
          categoryId: 'cat_haircut',
          salonId: 'salon_default',
          gender: Gender.women,
          availability: ServiceAvailability.both,
          price: 999,
          homePrice: 1299,
          durationMin: 50,
          images: [
            'https://images.unsplash.com/photo-1562322140-8baeececf3df?auto=format&fit=crop&w=1000&q=80',
          ],
          description: 'Custom face-framing layers with glossy salon blowout.',
        );

    final primaryImage = service.images.isNotEmpty
        ? service.images.first
        : 'https://images.unsplash.com/photo-1562322140-8baeececf3df?auto=format&fit=crop&w=1000&q=80';

    if (service.gender == Gender.men) {
      return _buildMenDetail(service, primaryImage);
    }

    switch (service.categoryId) {
      case 'cat_color':
        return _buildColorDetail(service, primaryImage);
      case 'cat_spa':
        return _buildSpaDetail(service, primaryImage);
      case 'cat_bridal':
        return _buildBridalDetail(service, primaryImage);
      case 'cat_nails':
        return _buildNailsDetail(service, primaryImage);
      default:
        return _buildHaircutDetail(service, primaryImage);
    }
  }

  List<String> _mergeGallery(String primary, List<String> extras) {
    final result = <String>[primary];
    for (final url in extras) {
      if (!result.contains(url)) result.add(url);
    }
    return result;
  }

  ServiceDetailModel _buildHaircutDetail(ServiceModel s, String primary) {
    return ServiceDetailModel(
      service: s,
      subtitle: 'Tailored precision styling with mirror-shine finish',
      gallery: _mergeGallery(primary, const [
        'https://images.unsplash.com/photo-1522337094846-8a818192de1f?auto=format&fit=crop&w=1000&q=80',
        'https://images.unsplash.com/photo-1519699047748-de8e457a634e?auto=format&fit=crop&w=1000&q=80',
        'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=1000&q=80',
      ]),
      rating: 4.9,
      reviewCount: 428,
      bookedCountLabel: '1.8k+',
      originalPrice: (s.price * 1.2).roundToDouble(),
      originalHomePrice:
          s.homePrice != null ? (s.homePrice! * 1.18).roundToDouble() : null,
      discountLabel: '15% OFF',
      highlights: const [
        'Senior Stylist',
        'Single-Use Cape',
        'Ammonia-Free Mist',
        'Face-Shape Consult',
      ],
      longDescription:
          'Begin with a personalized face-shape and texture consultation with our master stylist. Includes a soothing botanical wash, scalp pressure-point massage, precision layered cutting tailored to your natural movement, and a luminous round-brush blowout locked in with lightweight silk serum.',
      inclusions: const [
        ServiceStepModel(
          title: 'Style & Texture Consultation',
          description: 'Face-framing analysis and density assessment.',
          durationMin: 8,
        ),
        ServiceStepModel(
          title: 'Botanical Cleanse & Conditioning',
          description: 'Sulfate-free wash with hydrating micro-massage.',
          durationMin: 12,
        ),
        ServiceStepModel(
          title: 'Precision Layered Cut',
          description: 'Custom feathering and balanced volume sculpting.',
          durationMin: 18,
        ),
        ServiceStepModel(
          title: 'Gloss Blowout & Silk Finish',
          description: 'Heat-protected blowout with anti-humidity elixir.',
          durationMin: 12,
        ),
      ],
      productsUsed: const [
        ServiceProductModel(
          brand: 'Kérastase',
          name: 'Elixir Ultime Oil',
          benefit: 'Weightless mirror shine & frizz shield',
          imageUrl:
              'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=500&q=80',
        ),
        ServiceProductModel(
          brand: 'L’Oréal Pro',
          name: 'Absolut Repair Mask',
          benefit: 'Deep fiber resurfacing & softness',
          imageUrl:
              'https://images.unsplash.com/photo-1519823551278-64ac92734fb1?auto=format&fit=crop&w=500&q=80',
        ),
        ServiceProductModel(
          brand: 'Olaplex',
          name: 'No.7 Bonding Oil',
          benefit: 'Heat protection up to 230°C',
          imageUrl:
              'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=500&q=80',
        ),
      ],
      beforeAfter: const [
        BeforeAfterModel(
          title: 'Volume & Face-Framing Layers',
          beforeImage:
              'https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?auto=format&fit=crop&w=900&q=80',
          afterImage:
              'https://images.unsplash.com/photo-1519699047748-de8e457a634e?auto=format&fit=crop&w=900&q=80',
        ),
      ],
      hygieneNotes: const [
        'Freshly sterilized scissors & combs unsealed in front of you.',
        'Disposable neck strips, towels, and protective capes.',
        'Background-verified professionals with QR check-in safety.',
      ],
      reviews: _defaultWomenReviews(),
      ratingBreakdown: const {5: 0.84, 4: 0.11, 3: 0.03, 2: 0.01, 1: 0.01},
    );
  }

  ServiceDetailModel _buildColorDetail(ServiceModel s, String primary) {
    return ServiceDetailModel(
      service: s,
      subtitle: 'Hand-painted sunlit dimensions with bond-repair gloss',
      gallery: _mergeGallery(primary, const [
        'https://images.unsplash.com/photo-1519699047748-de8e457a634e?auto=format&fit=crop&w=1000&q=80',
        'https://images.unsplash.com/photo-1522337094846-8a818192de1f?auto=format&fit=crop&w=1000&q=80',
        'https://images.unsplash.com/photo-1595476108010-b4d1f102b1b1?auto=format&fit=crop&w=1000&q=80',
      ]),
      rating: 4.9,
      reviewCount: 312,
      bookedCountLabel: '950+',
      originalPrice: (s.price * 1.15).roundToDouble(),
      originalHomePrice:
          s.homePrice != null ? (s.homePrice! * 1.15).roundToDouble() : null,
      discountLabel: '12% OFF',
      highlights: const [
        'Bond Builder Included',
        'Ammonia-Free Gloss',
        'Skin-Tone Matched',
        'Color-Lock Care',
      ],
      longDescription:
          'Seamless, low-maintenance dimensional color crafted by our senior colorists. We pair custom freehand balayage placement with an Olaplex bond-multiplying additive and a luminous rose-gold toner so hair stays silky, strong, and radiant for weeks.',
      inclusions: const [
        ServiceStepModel(
          title: 'Shade & Undertone Mapping',
          description: 'Custom pigment blend matched to your skin tone.',
          durationMin: 15,
        ),
        ServiceStepModel(
          title: 'Freehand Balayage Painting',
          description: 'Precision sunlit placement with bond protector.',
          durationMin: 45,
        ),
        ServiceStepModel(
          title: 'Rose Gold Gloss Toning',
          description: 'Demi-permanent glass-shine toning ritual.',
          durationMin: 30,
        ),
        ServiceStepModel(
          title: 'Bond-Repair Mask & Blowout',
          description: 'Cuticle-sealing finish and soft wave styling.',
          durationMin: 30,
        ),
      ],
      productsUsed: const [
        ServiceProductModel(
          brand: 'Olaplex',
          name: 'No.1 & No.2 Bond System',
          benefit: 'Protects internal hair bonds during lift',
          imageUrl:
              'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=500&q=80',
        ),
        ServiceProductModel(
          brand: 'L’Oréal Pro',
          name: 'Dia Light Gloss',
          benefit: 'Acidic pH for luminous mirror sheen',
          imageUrl:
              'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=500&q=80',
        ),
      ],
      beforeAfter: const [
        BeforeAfterModel(
          title: 'Dimensional Gloss Transformation',
          beforeImage:
              'https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?auto=format&fit=crop&w=900&q=80',
          afterImage:
              'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=900&q=80',
        ),
      ],
      hygieneNotes: const [
        'Complimentary strand & sensitivity patch check before mixing.',
        'Sealed salon-grade tubes mixed fresh for your appointment.',
        'Stain-free draping and sanitized tinting brushes.',
      ],
      reviews: _defaultWomenReviews(),
      ratingBreakdown: const {5: 0.86, 4: 0.1, 3: 0.02, 2: 0.01, 1: 0.01},
    );
  }

  ServiceDetailModel _buildSpaDetail(ServiceModel s, String primary) {
    return ServiceDetailModel(
      service: s,
      subtitle: 'Deep botanical hydration & relaxing scalp therapy',
      gallery: _mergeGallery(primary, const [
        'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=1000&q=80',
        'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?auto=format&fit=crop&w=1000&q=80',
        'https://images.unsplash.com/photo-1522337094846-8a818192de1f?auto=format&fit=crop&w=1000&q=80',
      ]),
      rating: 4.9,
      reviewCount: 519,
      bookedCountLabel: '2.1k+',
      originalPrice: (s.price * 1.25).roundToDouble(),
      originalHomePrice:
          s.homePrice != null ? (s.homePrice! * 1.2).roundToDouble() : null,
      discountLabel: '20% OFF',
      highlights: const [
        'Pure Argan Oil',
        'Steam Infusion',
        'Scalp Massage',
        'Paraben Free',
      ],
      longDescription:
          'Restore dry, stressed strands with our signature Moroccan Argan Oil ritual. A warm aromatic oil massage releases tension and boosts scalp circulation, followed by a nutrient-dense mask under gentle micro-mist steam for lasting silkiness.',
      inclusions: const [
        ServiceStepModel(
          title: 'Detox Scalp Exfoliation',
          description: 'Clears buildup and refreshes follicles.',
          durationMin: 12,
        ),
        ServiceStepModel(
          title: 'Warm Argan Oil Massage',
          description: '20-minute relaxing neck, shoulder & scalp therapy.',
          durationMin: 20,
        ),
        ServiceStepModel(
          title: 'Micro-Mist Steam Mask',
          description: 'Deep keratin & moisture infusion into the cortex.',
          durationMin: 18,
        ),
        ServiceStepModel(
          title: 'Cool Rinse & Soft Dry',
          description: 'Locks cuticles flat for velvety shine.',
          durationMin: 10,
        ),
      ],
      productsUsed: const [
        ServiceProductModel(
          brand: 'Moroccanoil',
          name: 'Restorative Hair Mask',
          benefit: 'Argan oil + shea butter repair',
          imageUrl:
              'https://images.unsplash.com/photo-1519823551278-64ac92734fb1?auto=format&fit=crop&w=500&q=80',
        ),
        ServiceProductModel(
          brand: 'Kérastase',
          name: 'Fusio Scrub Apaisant',
          benefit: 'Soothes sensitive & dry scalp',
          imageUrl:
              'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=500&q=80',
        ),
      ],
      beforeAfter: const [
        BeforeAfterModel(
          title: 'Frizz Control & Mirror Hydration',
          beforeImage:
              'https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?auto=format&fit=crop&w=900&q=80',
          afterImage:
              'https://images.unsplash.com/photo-1522337094846-8a818192de1f?auto=format&fit=crop&w=900&q=80',
        ),
      ],
      hygieneNotes: const [
        'Sanitized steam nozzles and freshly laundered luxury towels.',
        'Single-use bowl liners and applicator spatulas.',
        'Verified spa specialists trained in pressure-point therapy.',
      ],
      reviews: _defaultWomenReviews(),
      ratingBreakdown: const {5: 0.88, 4: 0.09, 3: 0.02, 2: 0.01, 1: 0.0},
    );
  }

  ServiceDetailModel _buildBridalDetail(ServiceModel s, String primary) {
    return ServiceDetailModel(
      service: s,
      subtitle: 'Camera-ready HD airbrush artistry & bridal hairstyling',
      gallery: _mergeGallery(primary, const [
        'https://images.unsplash.com/photo-1595476108010-b4d1f102b1b1?auto=format&fit=crop&w=1000&q=80',
        'https://images.unsplash.com/photo-1519699047748-de8e457a634e?auto=format&fit=crop&w=1000&q=80',
        'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=1000&q=80',
      ]),
      rating: 5.0,
      reviewCount: 186,
      bookedCountLabel: '640+',
      originalPrice: (s.price * 1.16).roundToDouble(),
      originalHomePrice:
          s.homePrice != null ? (s.homePrice! * 1.15).roundToDouble() : null,
      discountLabel: 'LUXE DEAL',
      highlights: const [
        'HD Airbrush',
        'Hair & Draping',
        '16-Hr Wear Lock',
        'Luxury Kit',
      ],
      longDescription:
          'Curated exclusively for your milestone celebration. Includes skin-prep radiance therapy, weightless waterproof HD airbrush makeup matched to lighting conditions, couture hairstyling with floral/pin placement, and flawless outfit draping.',
      inclusions: const [
        ServiceStepModel(
          title: 'Skin Prep & Glow Primer',
          description: 'Hydration boost and pore-refining glass base.',
          durationMin: 20,
        ),
        ServiceStepModel(
          title: 'HD Airbrush Makeup',
          description: 'Sweat-proof luminous coverage & soft glam eyes.',
          durationMin: 60,
        ),
        ServiceStepModel(
          title: 'Couture Bridal Hairstyling',
          description: 'Floral updo, Hollywood waves, or braided look.',
          durationMin: 45,
        ),
        ServiceStepModel(
          title: 'Draping & Finishing Touches',
          description: 'Jewelry setting, dupatta pinning & lash finish.',
          durationMin: 25,
        ),
      ],
      productsUsed: const [
        ServiceProductModel(
          brand: 'Charlotte Tilbury',
          name: 'Flawless Filter',
          benefit: 'Red-carpet lit-from-within radiance',
          imageUrl:
              'https://images.unsplash.com/photo-1487412947147-5cebf100ffc2?auto=format&fit=crop&w=500&q=80',
        ),
        ServiceProductModel(
          brand: 'MAC Pro',
          name: 'Fix+ Stay Over',
          benefit: '16-hour transfer-resistant seal',
          imageUrl:
              'https://images.unsplash.com/photo-1595476108010-b4d1f102b1b1?auto=format&fit=crop&w=500&q=80',
        ),
      ],
      beforeAfter: const [
        BeforeAfterModel(
          title: 'Bridal Glow & Updo Finish',
          beforeImage:
              'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=900&q=80',
          afterImage:
              'https://images.unsplash.com/photo-1487412947147-5cebf100ffc2?auto=format&fit=crop&w=900&q=80',
        ),
      ],
      hygieneNotes: const [
        'Disposable mascara wands, sponges, and lip applicators.',
        'Hospital-grade brush sanitization between every booking.',
        'Sealed luxury makeup palettes and verified bridal artists.',
      ],
      reviews: _defaultWomenReviews(),
      ratingBreakdown: const {5: 0.94, 4: 0.05, 3: 0.01, 2: 0.0, 1: 0.0},
    );
  }

  ServiceDetailModel _buildNailsDetail(ServiceModel s, String primary) {
    return ServiceDetailModel(
      service: s,
      subtitle: 'Chip-resistant builder gel & custom champagne nail art',
      gallery: _mergeGallery(primary, const [
        'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=1000&q=80',
        'https://images.unsplash.com/photo-1487412947147-5cebf100ffc2?auto=format&fit=crop&w=1000&q=80',
      ]),
      rating: 4.8,
      reviewCount: 274,
      bookedCountLabel: '1.1k+',
      originalPrice: (s.price * 1.2).roundToDouble(),
      originalHomePrice:
          s.homePrice != null ? (s.homePrice! * 1.18).roundToDouble() : null,
      discountLabel: '15% OFF',
      highlights: const [
        'HEMA-Free Gel',
        'UV Cured',
        '21-Day Wear',
        'Custom Art',
      ],
      longDescription:
          'Pamper your hands with meticulous nail shaping, gentle Russian cuticle care, strengthening builder gel overlay, and bespoke nail art cured under low-heat LED lamps for up to 3 weeks of glossy perfection.',
      inclusions: const [
        ServiceStepModel(
          title: 'Shaping & Cuticle Grooming',
          description: 'Precision filing and hydrating cuticle prep.',
          durationMin: 15,
        ),
        ServiceStepModel(
          title: 'Builder Gel Coat',
          description: 'Self-leveling protective overlay for durability.',
          durationMin: 15,
        ),
        ServiceStepModel(
          title: 'Champagne Color & Art',
          description: 'Two coats plus custom accent designs.',
          durationMin: 18,
        ),
        ServiceStepModel(
          title: 'Cuticle Oil & Hand Massage',
          description: 'Nourishing finish with shea butter balm.',
          durationMin: 7,
        ),
      ],
      productsUsed: const [
        ServiceProductModel(
          brand: 'OPI GelColor',
          name: 'Stay Shiny Top Coat',
          benefit: 'High-gloss mirror seal up to 21 days',
          imageUrl:
              'https://images.unsplash.com/photo-1604654894610-df63bc536371?auto=format&fit=crop&w=500&q=80',
        ),
      ],
      beforeAfter: const [],
      hygieneNotes: const [
        'Single-use nail files, buffers, and orangewood sticks.',
        'UV-sterilized stainless cuticle pushers and nippers.',
      ],
      reviews: _defaultWomenReviews(),
      ratingBreakdown: const {5: 0.81, 4: 0.13, 3: 0.04, 2: 0.01, 1: 0.01},
    );
  }

  ServiceDetailModel _buildMenDetail(ServiceModel s, String primary) {
    return ServiceDetailModel(
      service: s,
      subtitle: 'Sharp bespoke grooming with hot-towel finish',
      gallery: _mergeGallery(primary, const [
        'https://images.unsplash.com/photo-1599351431202-1e0f0137899a?auto=format&fit=crop&w=1000&q=80',
        'https://images.unsplash.com/photo-1622286342621-4bd786c2447c?auto=format&fit=crop&w=1000&q=80',
        'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?auto=format&fit=crop&w=1000&q=80',
      ]),
      rating: 4.9,
      reviewCount: 364,
      bookedCountLabel: '1.6k+',
      originalPrice: (s.price * 1.2).roundToDouble(),
      originalHomePrice:
          s.homePrice != null ? (s.homePrice! * 1.18).roundToDouble() : null,
      discountLabel: '15% OFF',
      highlights: const [
        'Master Barber',
        'Fresh Blade',
        'Hot Towel Finish',
        'Scalp Refresh',
      ],
      longDescription:
          'Tailored grooming designed for clean structure and effortless upkeep. Combines precision clipper-over-comb blending, beard sculpting with crisp cheek/neck lines, soothing eucalyptus hot towel therapy, and matte clay styling.',
      inclusions: const [
        ServiceStepModel(
          title: 'Grooming Consultation',
          description: 'Crown, fade line & beard symmetry planning.',
          durationMin: 6,
        ),
        ServiceStepModel(
          title: 'Precision Cut & Fade',
          description: 'Seamless taper with scissor texturizing on top.',
          durationMin: 20,
        ),
        ServiceStepModel(
          title: 'Beard Sculpt & Hot Towel',
          description: 'Line-up, steam towel & soothing aftershave balm.',
          durationMin: 12,
        ),
        ServiceStepModel(
          title: 'Cool Rinse & Matte Finish',
          description: 'Refresh wash and natural hold styling.',
          durationMin: 7,
        ),
      ],
      productsUsed: const [
        ServiceProductModel(
          brand: 'American Crew',
          name: 'Matte Clay Styler',
          benefit: 'Workable medium hold without grease',
          imageUrl:
              'https://images.unsplash.com/photo-1622286342621-4bd786c2447c?auto=format&fit=crop&w=500&q=80',
        ),
        ServiceProductModel(
          brand: 'Beardo Luxe',
          name: 'Botanical Beard Elixir',
          benefit: 'Softens coarse hair & hydrates skin',
          imageUrl:
              'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?auto=format&fit=crop&w=500&q=80',
        ),
      ],
      beforeAfter: const [
        BeforeAfterModel(
          title: 'Executive Fade & Beard Detail',
          beforeImage:
              'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?auto=format&fit=crop&w=900&q=80',
          afterImage:
              'https://images.unsplash.com/photo-1599351431202-1e0f0137899a?auto=format&fit=crop&w=900&q=80',
        ),
      ],
      hygieneNotes: const [
        'Fresh sealed razor blade opened in front of you.',
        'Sterilized clipper guards, shears, and sanitized headrest.',
        'Background-verified barber with QR check-in safety.',
      ],
      reviews: const [
        ServiceReviewItem(
          id: 'rev_m1',
          authorName: 'Rohan Malhotra',
          avatarUrl:
              'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=300&q=80',
          rating: 5,
          dateLabel: '2 days ago',
          tags: ['Sharp Fade', 'Hygienic'],
          comment:
              'Best taper I have had in months. Hot towel finish felt super relaxing and Kabir nailed the beard symmetry.',
        ),
        ServiceReviewItem(
          id: 'rev_m2',
          authorName: 'Siddharth Rao',
          avatarUrl:
              'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=300&q=80',
          rating: 5,
          dateLabel: '1 week ago',
          tags: ['Punctual', 'Professional'],
          comment:
              'Booked home service for the first time — spotless setup, fresh blades, and zero mess left behind.',
        ),
      ],
      ratingBreakdown: const {5: 0.85, 4: 0.1, 3: 0.03, 2: 0.01, 1: 0.01},
    );
  }

  List<ServiceReviewItem> _defaultWomenReviews() {
    return const [
      ServiceReviewItem(
        id: 'rev_1',
        authorName: 'Ananya Sharma',
        avatarUrl:
            'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=300&q=80',
        rating: 5,
        dateLabel: '3 days ago',
        tags: ['Skilled', 'Hygienic', 'Polite'],
        comment:
            'Absolutely loved the consultation and finish! My hair felt noticeably softer and the shine lasted all week.',
      ),
      ServiceReviewItem(
        id: 'rev_2',
        authorName: 'Meera Kapoor',
        avatarUrl:
            'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=300&q=80',
        rating: 5,
        dateLabel: '1 week ago',
        tags: ['Punctual', 'Luxury Feel'],
        comment:
            'Everything was unsealed fresh in front of me. The stylist listened carefully and delivered the exact look I wanted.',
      ),
      ServiceReviewItem(
        id: 'rev_3',
        authorName: 'Priya Nair',
        avatarUrl:
            'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=300&q=80',
        rating: 4,
        dateLabel: '2 weeks ago',
        tags: ['Professional'],
        comment:
            'Great products and relaxing salon ambience. Will definitely rebook before the festive season.',
      ),
    ];
  }
}
