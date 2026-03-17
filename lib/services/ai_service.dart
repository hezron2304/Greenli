import 'package:google_generative_ai/google_generative_ai.dart';
import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';

class InsightResult {
  final String text;
  final bool isAI;

  InsightResult({required this.text, required this.isAI});
}

class AiService {
  // TODO: Replace with your actual Gemini API Key or load from flutter_dotenv
  static const String _apiKey = 'AIzaSyDVoDsMNSQSOAHE-xaekbHnDllTjEqjnrw';

  static final Map<String, List<String>> _staticInsights = {
    'hot': [
      "Tingkat evapotranspirasi sangat tinggi. Segera aplikasikan mulsa pelindung untuk mengurangi penguapan tanah.",
      "Suhu esktrem mengancam stomata daun. Lakukan irigasi tetes (drip) perlahan di area perakaran pada sore hari.",
      "Radiasi UV melampaui batas aman. Gunakan jaring peneduh (paranet) 60% untuk bibit yang baru dipindah tanam.",
      "Stres panas pada tanaman memicu gugur bunga. Pertahankan kelembapan media tanam tanpa menggenangi guludan.",
      "Suhu di atas 30°C mendisrupsi fotosintesis. Hindari penyemprotan pupuk daun di siang bolong untuk mencegah plasmolisis.",
      "Terik matahari mempercepat dehidrasi sel jaringan. Optimalisasikan pasokan air tanah via penyiraman pagi buta.",
      "Kurangi aktivitas mekanis di lahan saat puncak panas untuk mencegah kerusakan fisik yang memicu infeksi kambuhan.",
      "Gunakan penutup tajuk sementara guna membiaskan intensitas cahaya tinggi yang dapat membakar pigmen klorofil.",
      "Cuaca panas ekstrem meningkatkan aktivitas hama kutu daun (Aphids); segera lakukan pemantauan di bilah bawah daun.",
      "Tunda aplikasi pestisida berbahan aktif pekat (EC) karena cuaca terik dapat memicu fitotoksisitas pada jaringan muda.",
      "Tingkatkan rasio kalium (K) dalam pemupukan susulan untuk menebalkan dinding sel dan resiliensi terhadap cekaman panas.",
      "Perhatikan gejala layu merana di siang hari; jika kembali segar di sore hari, itu adaptasi normal, bukan layu bakteri.",
      "Berikan naungan ekstra pada persemaian sayuran daun guna mempertahankan turgor sel saat indeks UV mematikan.",
      "Suhu persisten yang tinggi butuh keseimbangan kalsium (Ca) agar terhindar dari blossom-end rot pada komoditas tomat.",
      "Waspadai ledakan populasi tungau merah (Spider Mite) yang sangat menyukai resimen daun kering di cuaca panas.",
      "Hindari pemupukan urea (Nitrogen) berlebih saat suhu memuncak; ini dapat memacu pertumbuhan rebah yang rentan terbakar.",
      "Percepat durasi rotasi penyiraman dari interval dua kali sehari menjadi tiga kali pada fase pembungaan rawan.",
      "Monitor level air tangki hidroponik Anda; suhu larutan nutrisi yang tinggi menurunkan persentase oksigen terlarut (DO).",
      "Lakukan pengabutan ringan (misting) di atas kanopi hanya jika udara tidak terlalu kering agar daun cepat mengering.",
      "Pasang lembaran plastik reflektif di dasar bedengan untuk memantulkan radiasi mematikan dan meregulasi iklim mikro.",
      "Waktu terbaik pengolahan tanah dangkal (pendangiran) adalah sore hari guna mencegah penguapan mendadak unsur hara.",
      "Singkirkan sisa-sisa tanaman mati dari lahan kering ini karena berpotensi menjadi biang api alami atau sarang patogen.",
      "Suhu ekuivalen 30°C+ cocok untuk solarisasi media tanam; manfaatkan untuk mematikan nematoda sisa panen lalu.",
      "Aplikasi asam amino spektrum luas sangat disarankan guna merangsang resiliensi tanaman merespon heat-shock proteins.",
      "Pertebal lapisan kompos di dasar tajuk untuk insulasi termal alami yang menjaga suhu akar tetap sejuk dan kondusif."
    ],
    'humid': [
      "Tingkat kelembapan mendekati titik embun. Lakukan pemangkasan tunas merambat untuk memperlancar aerasi di sela tajuk.",
      "Kondisi lembap memacu sporulasi fungi. Semprotkan fungisida kontak berbahan aktif Mankozeb secara preventif.",
      "Kelembapan di atas 80% meningkatkan risiko busuk batang (Phytophthora); pastikan drainase bedengan bekerja optimal.",
      "Waspadai bercak daun akibat bakteri Pseudomonas. Hindari penyiraman sentuh daun (overhead sprinkler) sistemik.",
      "Sirkulasi udara pasif di bawah daun sedang terhambat. Minimalisir kanopi rindang pada komoditas sayuran buah.",
      "Tingkat infeksi jamur tepung (Powdery Mildew) meroket di cuaca ini. Berikan jarakan ekstra antar tanaman saat rotasi.",
      "Kelembapan berlebih menunda transpirasi normal. Kurangi debit irigasi harian hingga tanah dirasa sedikit mengering.",
      "Sanitasi lahan mutlak diperlukan. Cabut segera gulma berdaun lebar yang menjadi inang patogen di cuaca lembap.",
      "Untuk bedengan bersaluran air, cek secara berkala dan pastikan tidak ada genangan pekat yang memicu anoksia akar.",
      "Aplikasi pupuk kalsium-boron cair membantu membentengi sel integumen daun dari tusukan spora jamur di malam hari.",
      "Hentikan sementara pemupukan nitrogen berat karena memicu pertumbuhan vegetatif rentan yang disukai kapang lendir.",
      "Pantau kemunculan siput darat dan lintah bulan (slugs) yang menyukai habitat lembap dengan umpan moluskisida.",
      "Kelembapan tinggi dan suhu konstan adalah zona bahaya antraknosa (Patek) pada cabai; aplikasikan agen hayati Trichoderma.",
      "Guludan yang terlalu rapat akan menyimpan mikroiklim basah yang merugikan kelangsungan pembungaan sempurna.",
      "Cabut helaian daun tua yang menyentuh tanah berair langsung untuk memutus siklus infeksi primer dari percikan.",
      "Gunakan mulsa plastik hitam perak agar cipratan air hujan/embun tidak langsung melontarkan patogen tanah ke daun.",
      "Perhatikan ujung tajuk untuk gejala layu Fusarium. Segera isolasi tanaman yang menunjukkan klorosis daun parsial.",
      "Lakukan rotasi bedengan searah dengan arah angin dominan agar sapuan angin bisa mengusir stagnasi uap air terjebak.",
      "Pada rumah kaca (Greenhouse), buka jendela ventilasi atas/samping penuh (roll-up) untuk regenerasi pasokan angin ideal.",
      "Di kondisi ini, panen selektif dilakukan setelah embun pagi mengering untuk mencegah kontaminasi kapang pascapanen.",
      "Kurangi intensitas embun beku/basah via aerator kipas mekanis jika mengelola pertanian tertutup mutakhir (Indoor).",
      "Penyakit karat daun (Rust) pada jagung merajalela di tingkat lembap kental; jangan biarkan spora bersarang semalam.",
      "Perhatikan kesehatan akar napas. Pada tanah liat berat, kelembapan tinggi langsung membungkam asupan oksigen akar.",
      "Pastikan takaran pestisida tidak meleset berlebihan karena daun lembap akan membuat larutan terlalu cepat teler/luruh.",
      "Aplikasikan PGPR (Plant Growth Promoting Rhizobacteria) untuk menginvasi ruang gerak patogen di rzosfer lembap."
    ],
    'dry': [
      "Kelembapan absolut merosot tajam. Aktifkan sistem irigasi kabut (misting) interval pendek guna menjaga iklim mikro.",
      "Kecepatan transpirasi melebihi serapan akar. Perlebar cakupan penyiraman memutar hingga seluruh area kanopi basah.",
      "Udara kering mempermudah dispersi hama trips dan tungau. Aplikasikan minyak mimba (Neem oil) sebagai pestisida nabati.",
      "Laju penguapan menghantarkan garam ke permukaan (salinisasi). Perbanyak pembilasan tanah (leaching) bila menanam di pot.",
      "Tanam sabuk penahan angin (windbreak) berupa pohon lamtoro/sengon pinggiran agar kelembapan internal bedengan awet.",
      "Tingkatkan perendaman mulsa jerami, namun awasi suhu bawahnya agar mikroba tidak over-fermentasi yang membakar akar.",
      "Angin kering berpotensi menggugurkan bunga. Pastikan asupan unsur mikro (B, Mo) tersedia di jaringan tanaman secara holistik.",
      "Atur penjadwalan irigasi malam hari di mana stornata tertutup penuh, memaksimalkan infiltrasi air gravitasi tanpa penguapan.",
      "Cuaca kering (Humidity < 40%) melemahkan patogen jamur, ini saat terbaik untuk intervensi penyemprotan asam humat absolut.",
      "Berikan agen pembasah (wetting agent/penembus) pada larutan pupuk daun agar presipitasi cairan tidak langsung mengering.",
      "Singkirkan sisa keropeng daun terinfeksi karena spora patogen dalam keadaan dorman kering menanti titik jenuh hujan pertama.",
      "Aplikasi hydrogel pada dasar lubang tanam sangat krusial dalam mencegat defisit kelembapan berkepanjangan pada musim ini.",
      "Cek kondisi lapisan keras tanah (hardpan). Permukaan tanah yang terlampau retak mempercepat evaporasi air pori mendalam.",
      "Minimalisir pengolahan tanah agresif (bajak traktor) agar lajur kapiler air tanah tidak hancur dan beroksidasi mengkristal.",
      "Sempurnakan nutrisi fosfor (P) guna memicu kemandirian laju eksudat akar dalam mencari ceruk air subteranean terpencil.",
      "Apabila daun pucuk melintir ke atas, itu indikasi mekanisme adaptif tanaman melawan udara kering. Lanjutkan siram rutin.",
      "Udara kering kronis sering memicu krisis kalsium absolut pada titik tumbuh ujung. Gunakan kapur kalsit terlarut nano.",
      "Intensitas cuaca ini merestriksi penyerapan unsur tembaga (Cu). Berikan kela mikro terpadu pada media bukan di daun.",
      "Gunakan mulsa batuan (gravel) pada komoditas xerofit atau berkayu untuk menyerap embun termal malam dan menahan air.",
      "Sirkulasikan sumber udara balik (re-circulation) dalam budidaya tertutup agar molekul uap air yang ada tidak terbuang sia-sia.",
      "Jauhkan tumpukan pupuk kandang mentah dari area budidaya karena amonia menguap cepat menyiksa konjungtiva tanaman.",
      "Perhatikan pH pasca-penyiraman sumur bor. Air sadah sering memicu endapan kapur pekat pada nozzle driptape di udara kering.",
      "Biarkan tajuk bawah sedikit rimbun untuk membayangi rzosfer terluar selama masa penantian kelembapan stabil alamiah.",
      "Buat sistem bedeng dangkal berbentuk basin (cungkil) kecil di sekeliling batang untuk memusatkan retensi air vertikal.",
      "Periksa populasi serangga polinator, karena kelenjar madu (nektar) murni tanaman bisa mengering tanpa cadangan air."
    ],
    'normal': [
      "Kondisi biosfer sangat seimbang. Lanjutkan pemberian pupuk NPK berimbang mengikuti tren kalender penanaman standar.",
      "Sirkulasi cuaca ideal adalah waktu yang tepat untuk memperbanyak bibit melalui stek batang karena tingkat stres sangat minim.",
      "Lakukan scouting (pemantauan) preventif terhadap gejala malnutrisi mikronutrien di daun primer mumpung cuaca stabil.",
      "Manfaatkan cuaca mendukung ini untuk panen raya buah dan sayur guna memaksimalkan indeks kemanisan (Brix) alami.",
      "Gemburkan batas guludan untuk memastikan asupan aerasi mikrosistem pori tanah berjalan organik pasca pemupukan dasar.",
      "Cek buku log pertanian Anda; cuaca normal sempurna untuk melaksanakan jadwal vaksinasi/imunisasi nabati terjadwal.",
      "Pertahankan rasio gulma menguntungkan di batasan lajur jalan lahan sebagai tempat bernaung predator hama alami botani.",
      "Suhu dan presipitasi yang moderat sangat aman untuk aplikasi pupuk organik cair (POC) ekstensif di pucuk tunas ketiak.",
      "Lakukan eradikasi selektif rimpang liar tanpa mengorbankan stabilitas topsoil, kondisi sekarang mengefisienkan proses ini.",
      "Indeks cuaca bersahabat. Pasang perangkap kuning feromon ekstra untuk menjaring hama serangga kutu kebul perusak.",
      "Manfaatkan momentum turgiditas sel puncak ini dengan merangsang bunga via fito-hormon perangsang GA3 (Giberelin).",
      "Persebaran kompos Trichoderma berjalan paling masif pada interval iklim normal harian; tuangkan merata pada tajuk bawah.",
      "Uji derajat kebasaan (pH) silang dengan EC (Electrical Conductivity) tanah untuk presisi takar rasio konversi unsur hara.",
      "Gulung sementara plastik UV atau naungan buatan agar spektrum cahaya alami penuh mensintesis karbon karbohidrat daun.",
      "Pilah tunas air tidak produktif yang tumbuh pasif di antara ketiak daun V untuk melokasiasikan energi ke pembungaan.",
      "Buat pupuk bokashi suplemen harian, mikrobia fermentasi bekerja sempurna di temperatur ruangan makroskopik normal.",
      "Bantu penyerbukan mekanis manual pada tanaman berjenis kelamin ganda (monoecious) di pagi hari pada cuaca sejuk.",
      "Analisis kepekatan daun tua, jika rasio pudar tinggi saat kondisi kondusif ini, berarti ada hambatan vaskular di sistem internal.",
      "Fokuskan perhatian pada pemeliharaan alat-alat pertanian presisi, seperti nosel semprot dan meteran IoT penyimpan data.",
      "Iklim merata membantu daya tumbuh kecambah (vigor) melesat kuat, semai benih kelas platinum pada palet yang siap dipindah.",
      "Cegah tumpang tindih akar (root-bounding) di wadah persemaian karena kecepatan vegetatif melaju optimal saat cuaca standar.",
      "Inokulasikan mikoriza ke zona rzosfer secara terstruktur guna membina kerjasama mutualisme hara antara fungi dan akar serabut.",
      "Pelihara kestabilan mikrobiom perakaran dengan menyuntikkan dekomposer molase tipis pada sumber kanal irigasi utama.",
      "Siapkan jalur panen yang kuat; iklim konstan membuat proses mobilisasi alat berat perontok jauh lebih stabil tanahnya.",
      "Revisi Rencana Definitif Kebutuhan Kelompok (RDKK) Pertanian mumpung cuaca statis mengijinkan perhitungan stok lapangan teliti."
    ]
  };

  Future<InsightResult> getAIInsight(double temp, double uvIndex, int humidity) async {
    final stopwatch = Stopwatch()..start();

    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: _apiKey,
      );

      final prompt =
          "Kamu adalah asisten ahli pertanian Greenli. Berdasarkan data Suhu: ${temp.toString()}°C, UV: ${uvIndex.toString()}, dan Kelembapan: ${humidity.toString()}%, berikan 1 saran praktis dan unik untuk petani. Jangan mengulang jawaban yang sama.";

      final response = await model.generateContent([Content.text(prompt)]).timeout(
        const Duration(seconds: 5),
      );
      
      final text = response.text?.trim() ?? "";
      if (text.isNotEmpty) {
        await _enforceMinDelay(stopwatch);
        return InsightResult(text: text, isAI: true);
      } else {
        throw Exception("Empty response");
      }
    } catch (e) {
      debugPrint("Debug API: $e");
      final text = _getSmartFallback(temp, uvIndex, humidity);
      await _enforceMinDelay(stopwatch);
      return InsightResult(text: text, isAI: false);
    }
  }

  Future<void> _enforceMinDelay(Stopwatch stopwatch) async {
    final elapsed = stopwatch.elapsedMilliseconds;
    if (elapsed < 1500) {
      await Future.delayed(Duration(milliseconds: 1500 - elapsed));
    }
  }

  String _getSmartFallback(double temp, double uvIndex, int humidity) {
    final rand = Random();
    String category = 'normal';

    if (temp > 30.0 || uvIndex > 8.0) {
      category = 'hot';
    } else if (humidity > 80) {
      category = 'humid';
    } else if (humidity < 40) {
      category = 'dry';
    }

    final pool = _staticInsights[category] ?? _staticInsights['normal']!;
    return pool[rand.nextInt(pool.length)];
  }
}
