#!/bin/bash

START_PATH=$(pwd)

BUILD_LIBBINIO=1
BUILD_ADPLUG=1
BUILD_GME=1
BUILD_MPG123=1
BUILD_LIBVGM=1

function remake_dir() {
  rm -rf $1
  mkdir $1
}

function disable_all() {
  BUILD_LIBBINIO=0
  BUILD_ADPLUG=0
  BUILD_GME=0
  BUILD_MPG123=0
  BUILD_LIBVGM=0
}

if [ "$#" -le 0 ]; then
  echo "Usage: limux_update_dependencies <path>"
  exit 1
fi

# check arguments
for arg in "$@";
do
  if [ $arg = --libbinio_only ]; then
    disable_all
    BUILD_LIBBINIO=1
  fi
  if [ $arg = --adplug_only ]; then
    disable_all
    BUILD_ADPLUG=1
  fi
  if [ $arg = --gme_only ]; then
    disable_all
    BUILD_GME=1
  fi
  if [ $arg = --mpg123_only ]; then
    disable_all
    BUILD_MPG123=1
  fi
  if [ $arg = --libvgm_only ]; then
    disable_all
    BUILD_LIBVGM=1
  fi
done

mkdir -p $1
cd $1

# libbinio
if [ $BUILD_LIBBINIO -eq 1 ]; then
  if [ ! -d "libbinio" ];
  then
    git clone https://github.com/NewCreature/libbinio.git
  fi
  cd libbinio
  git pull
  make -f makefile.linux
  sudo make -f makefile.linux install
  cd ..
fi

# adplug
if [ $BUILD_ADPLUG -eq 1 ]; then
  if [ ! -d "adplug" ];
  then
    git clone https://github.com/NewCreature/adplug.git
  fi
  cd adplug
  git pull
  make -f makefile.linux
  sudo make -f makefile.linux install
  cd ..
fi

# libgme
if [ $BUILD_GME -eq 1 ]; then
  if [ ! -d "libgme" ];
  then
    git clone https://github.com/NewCreature/libgme.git
  fi
  cd libgme
  git pull
  remake_dir _build
  cd _build
  cmake ..
  make
  sudo make install
  cd ..
  cd ..
fi

# mpg123
if [ $BUILD_MPG123 -eq 1 ]; then
  if [ ! -d "mpg123" ];
  then
    git clone https://github.com/NewCreature/mpg123.git
  fi
  cd mpg123
  git pull
  ./configure --enable-shared=no --enable-static=yes --with-cpu=generic
  make clean
  make
  sudo make install
  cd ..
fi

# libvgm
if [ $BUILD_LIBVGM -eq 1 ]; then
  if [ ! -d "libvgm" ];
  then
    git clone https://github.com/ValleyBell/libvgm.git
  fi
  cd libvgm
  git pull
  remake_dir _build
  cd _build
  cmake .. -DBUILD_PLAYER=OFF -DBUILD_VGM2WAV=OFF -DUTIL_CHARCNV_ICONV=OFF -DUTIL_CHARCNV_WINAPI=OFF -DUTIL_CHARSET_CONV=OFF
  make
  sudo make install
  cd ..
  cd ..
fi

# return to original location
cd $START_PATH
