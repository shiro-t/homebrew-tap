class Nvi2 < Formula
  desc "Multibyte fork of the nvi editor for BSD  with multibyte cursor patch and pr-170"
  homepage "https://github.com/lichray/nvi2"
  url "https://github.com/lichray/nvi2/archive/refs/tags/v2.2.2.tar.gz"
  sha256 "a1ad5d7c880913992a116cba56e28ee8e7d1f59a7f10e5a9b2ce6d105decb59c"
  license "BSD-3-Clause"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/shiro-t/tap"
    manifest_sha256 "8790510f7b9ad8794618a6c00be59f3bc5c094714aece738c87b57b52f0fbfcc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "ef2f6feacc4174b4b1a150decb4d33daaeed21c9409c985b8a91c4101185ce71"
  end

  depends_on "cmake" => :build
  depends_on :macos

  patch :DATA

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    man1.install "man/vi.1" => "nvi.1"
    bin.install "build/nvi"
  end

  test do
    (testpath/"test").write("This is toto!\n")
    pipe_output("#{bin}/nvi -e test", "%s/toto/tutu/g\nwq\n")
    assert_equal "This is tutu!\n", File.read("test")
  end
end
__END__
diff -rcN orig/vi/vs_line.c dest/vi/vs_line.c
*** orig/vi/vs_line.c	Thu Dec  3 15:22:50 2026
--- dest/vi/vs_line.c	Thu Dec  3 15:30:26 2026
***************
*** 47,52 ****
--- 47,54 ----
  	CHAR_T *p;
  	CHAR_T *cbp, *ecbp, cbuf[128];
  	ARG_CHAR_T ch = '\0';
+ 	size_t offset_in_char_orig, partial_wrap_count;
+ 	SMAP *ttsmp;
  
  #if defined(DEBUG) && 0
  	TRACE(sp, "vs_line: row %u: line: %u off: %u\n",
***************
*** 216,221 ****
--- 218,224 ----
  	if (skip_cols == 0) {
  		smp->c_sboff = offset_in_line = 0;
  		smp->c_scoff = offset_in_char = 0;
+ 		partial_wrap_count = 0;
  		p = &p[offset_in_line];
  		goto display;
  	}
***************
*** 224,229 ****
--- 227,233 ----
  	if (is_cached) {
  		offset_in_line = smp->c_sboff;
  		offset_in_char = smp->c_scoff;
+ 		partial_wrap_count = 0;
  		p = &p[offset_in_line];
  
  		/* Set cols_per_screen to 2nd and later line length. */
***************
*** 242,247 ****
--- 246,260 ----
  			offset_in_line = tsmp->c_eboff + 1;
  			offset_in_char = 0;
  		}
+ 		if (tsmp != HMAP &&
+ 			SMAP_CACHE(ttsmp = tsmp - 1) && ttsmp->lno == tsmp->lno) {
+ 			if (ttsmp->c_eclen != ttsmp->c_ecsize) {
+ 				if (partial_wrap_count > 0) {
+ 					offset_in_line--;
+ 					partial_wrap_count--;
+ 				}
+ 			}
+ 		}
  
  		/* Put starting info for this line in the cache. */
  		smp->c_sboff = offset_in_line;
***************
*** 257,262 ****
--- 270,276 ----
  	scno = 0;
  	offset_in_line = 0;
  	offset_in_char = 0;
+ 	partial_wrap_count = 0;
  
  	/* Do it the hard way, for leftright scrolling screens. */
  	if (O_ISSET(sp, O_LEFTRIGHT)) {
***************
*** 309,314 ****
--- 323,329 ----
  		if (scno != 0) {
  			smp->c_sboff = offset_in_line;
  			smp->c_scoff = offset_in_char = chlen - scno;
+ 			partial_wrap_count++;
  			--p;
  		} else {
  			smp->c_sboff = ++offset_in_line;
***************
*** 336,341 ****
--- 351,357 ----
  
  	/* This is the loop that actually displays characters. */
  	ecbp = (cbp = cbuf) + SIZE(cbuf) - 1;
+ 	offset_in_char_orig = offset_in_char;
  	for (is_partial = 0, scno = 0;
  	    offset_in_line < len; ++offset_in_line, offset_in_char = 0) {
  		if ((ch = *p++) == '\t' && !list_tab) {
***************
*** 354,371 ****
  		 * characters to display on the next screen, its lno/off won't
  		 * match up in that case.
  		 */
! 		if (scno >= cols_per_screen) {
  			if (is_tab == 1) {
! 				chlen -= scno - cols_per_screen;
  				smp->c_ecsize = smp->c_eclen = chlen;
  				scno = cols_per_screen;
  			} else {
  				smp->c_ecsize = chlen;
! 				chlen -= scno - cols_per_screen;
  				smp->c_eclen = chlen;
  
! 				if (scno > cols_per_screen)
  					is_partial = 1;
  			}
  			smp->c_eboff = offset_in_line;
  
--- 370,389 ----
  		 * characters to display on the next screen, its lno/off won't
  		 * match up in that case.
  		 */
! 		if (scno >= cols_per_screen + offset_in_char_orig) {
  			if (is_tab == 1) {
! 				chlen -= scno - cols_per_screen - offset_in_char_orig;
  				smp->c_ecsize = smp->c_eclen = chlen;
  				scno = cols_per_screen;
  			} else {
  				smp->c_ecsize = chlen;
! 				chlen -= scno - cols_per_screen - offset_in_char_orig;
  				smp->c_eclen = chlen;
  
! 				if (scno > cols_per_screen + offset_in_char_orig) {
  					is_partial = 1;
+ 					partial_wrap_count++;
+ 				}
  			}
  			smp->c_eboff = offset_in_line;
  
diff -rcN orig/vi/vs_refresh.c dest/vi/vs_refresh.c
*** orig/vi/vs_refresh.c	Thu Dec  3 15:33:25 2026
--- dest/vi/vs_refresh.c	Thu Dec  3 16:52:33 2026
***************
*** 20,25 ****
--- 20,26 ----
  #include <stdio.h>
  #include <stdlib.h>
  #include <string.h>
+ #include <wchar.h>
  
  #include "../common/common.h"
  #include "vi.h"
***************
*** 725,731 ****
  		vs_modeline(sp);
  
  	if (LF_ISSET(UPDATE_CURSOR)) {
! 		(void)gp->scr_move(sp, y, SCNO);
  
  		/*
  		 * XXX
--- 726,749 ----
  		vs_modeline(sp);
  
  	if (LF_ISSET(UPDATE_CURSOR)) {
! 
! 		size_t cur_scno = SCNO;
! 		CHAR_T *cp;
! 		size_t clen;
! 		size_t min_col = O_ISSET(sp, O_NUMBER) ? O_NUMBER_LENGTH : 0;
! 
! 		// if (!F_ISSET(sp, SC_TINPUT) && !O_ISSET(sp, O_LIST) &&
! 		if (!O_ISSET(sp, O_LIST) &&
! 		    db_get(sp, LNO, 0, &cp, &clen) == 0 && CNO < clen &&
! 		    wcwidth(cp[CNO]) == 2 && cur_scno > min_col) {
! 			if (!F_ISSET(sp, SC_TINPUT) ||
! 			    (CNO >= OCNO && CNO > 0 && cp[CNO] != ' '))
! 			        cur_scno -= 1;
!                     }
! 
! 
! 		// (void)gp->scr_move(sp, y, SCNO);
! 		(void)gp->scr_move(sp, y, cur_scno);
  
  		/*
  		 * XXX
