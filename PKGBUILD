# Maintainer: anto426
pkgname=anto426-material-icons
pkgver=0.45.2
pkgrel=1
pkgdesc='Google Material Symbols icon theme for Anto426'
arch=('any')
url='https://github.com/Arch-repo/Anto426-material-icons'
license=('Apache-2.0')
depends=('hicolor-icon-theme')
makedepends=('bash')
options=('!strip')
source=()
sha256sums=()

build() {
  cd "$startdir"
  ./scripts/build-theme.sh
}

package() {
  cd "$startdir"
  install -dm755 "$pkgdir/usr/share/icons"
  cp -a "icons/Anto426-Material" "$pkgdir/usr/share/icons/Anto426-Material"

  install -Dm644 vendor/source/LICENSE "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
  install -Dm644 NOTICE.google "$pkgdir/usr/share/licenses/$pkgname/NOTICE.google"
  install -Dm644 README.md "$pkgdir/usr/share/doc/$pkgname/README.md"
}

