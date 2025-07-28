# download_albums.sh

Download several videos in parallel.

## Description

This is a BASH script that will take a playlist
URL and download each item in the playlist.

## Getting Started
Install it and use it.

### Dependencies

yt-dlp and BASH.

### Installing

* Download the script and place it in a folder in your path.
* Mark script executable.

### Executing program

* Run the script like any normal BASH script.
* Supply a playlist URL on the argument list with an optional number to set the number of processes to use.
* A cookies file can be supplied as an environment variable. (Not yet implemented)
```
$ download_albums.sh {URL} [n] [music dir]
```

## Help

Check the help.
```
download_albums.sh -h
```

## Authors

Robert Blank

[@evilrob@mastodon.social](https://mastodon.social/@evilrob)

## Version History

* 0.1
    * Initial Release

## License

This project is licensed under the [CC0 1.0 Universal] License - see the LICENSE.md file for details

## Acknowledgments

Inspiration, code snippets, etc.
* [awesome-readme](https://github.com/matiassingers/awesome-readme)
* [PurpleBooth](https://gist.github.com/PurpleBooth/109311bb0361f32d87a2)
* [dbader](https://github.com/dbader/readme-template)
* [zenorocha](https://gist.github.com/zenorocha/4526327)
* [fvcproductions](https://gist.github.com/fvcproductions/1bfc2d4aecb01a834b46)
