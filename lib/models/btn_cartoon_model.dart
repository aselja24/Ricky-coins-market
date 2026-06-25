class BtnCartoonModel {
  String url;
  String image;
  BtnCartoonModel({required this.url, required this.image});

  static List<BtnCartoonModel> getListCartoonModels() {
    List<BtnCartoonModel> mainListCartoon = [];

    mainListCartoon = [
      BtnCartoonModel(
        url: 'https://www.kinopoisk.ru/lists/movies/genre--anime/?utm_referrer=www.google.com',
        image: 'assets/images/kino.png',
      ),
      BtnCartoonModel(
        url: 'https://2x2tv.ru/',
        image: 'assets/images/2x2.jpeg',
      ),
      BtnCartoonModel(
        url: 'https://www.cartoonnetwork.co.uk/videos',
        image: 'assets/images/cartoon_network_logo.png',
      ),
      BtnCartoonModel(
        url: 'https://www.adultswim.com/videos/rick-and-morty',
        image: 'assets/images/adult_swim_logo.jpg',
      ),
      BtnCartoonModel(
        url: 'https://www.youtube.com/@disneyanimation',
        image: 'assets/images/disney_logo.png',
      ),
      BtnCartoonModel(
        url: 'https://www.youtube.com/@netflixfamily',
        image: 'assets/images/netflix_anim_logo.jpg',
      ),
      BtnCartoonModel(
        url: 'https://rickandmorty.com/',
        image: 'assets/images/rick_and_morty_logo.jpg',
      ),
    ];

    return mainListCartoon;
  }
}