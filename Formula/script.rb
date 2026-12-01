class Script < Formula
  desc "FreeBSD  command with -w option"
  homepage "https://man.freebsd.org/cgi/man.cgi?query=script"
  url "https://raw.githubusercontent.com/freebsd/freebsd-src/8ceac8e13dccbe4e177c8f2f443b87b7d2e3edb3/usr.bin/script/script.c"
  version "15.1.0"
  sha256 "3d4b03a3c150ed733f6824042bdccbd9ce9e6cea0c676ed19a1cdb4aee3ebdf9"
  license "BSD-3-Clause"

  bottle do
    root_url "https://ghcr.io/v2/shiro-t/tap"
    rebuild 1
    manifest_sha256 "62fa289a4d7034af750c286315318c0077356a9c93a95204af8ec75572136659"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "97dc26c3cf84fa5dc67a0adda712d9cb217cbb6a7e0ad82a8260516cafe4a2f0"
  end

  depends_on :macos

  patch :DATA

  deny_network_access!

  def install
    system ENV.cc, "-o", "script", "script.c", "-lutil"
    bin.install %w[script]
    # man1.install Dir["*.1"]
  end

  test do
    assert_path_exists bin/"script"
  end
end

__END__
*** _orig/script.c	Tue Nov 24 19:08:50 2026
--- ./script.c	Tue Dec  1 10:50:42 2026
***************
*** 38,50 ****
--- 38,56 ----
  #include <sys/queue.h>
  #include <sys/uio.h>
  #include <sys/endian.h>
+ #ifndef __APPLE__
  #include <dev/filemon/filemon.h>
+ #endif
  
  #include <assert.h>
  #include <err.h>
  #include <errno.h>
  #include <fcntl.h>
+ #ifdef __APPLE__
+ #include <util.h>
+ #else
  #include <libutil.h>
+ #endif
  #include <paths.h>
  #include <signal.h>
  #include <stdio.h>
***************
*** 145,153 ****
--- 151,161 ----
  		case 'F':
  			Fflg = 1;
  			break;
+ #ifndef __APPLE__
  		case 'f':
  			fflg = 1;
  			break;
+ #endif
  		case 'k':
  			kflg = 1;
  			break;
***************
*** 190,195 ****
--- 198,204 ----
  	if ((fscript = fopen(fname, pflg ? "r" : aflg ? "a" : "w")) == NULL)
  		err(1, "%s", fname);
  
+ #ifndef __APPLE__
  	if (fflg) {
  		asprintf(&fmfname, "%s.filemon", fname);
  		if (!fmfname)
***************
*** 203,208 ****
--- 212,218 ----
  		if (ioctl(fm_fd, FILEMON_SET_FD, &fm_log) < 0)
  			err(1, "Cannot set filemon log file descriptor");
  	}
+ #endif
  
  	if (pflg)
  		playback(fscript);
***************
*** 244,253 ****
--- 254,265 ----
  			}
  		}
  		fflush(fscript);
+ #ifndef __APPLE__
  		if (fflg) {
  			(void)printf("Filemon started, output file is %s\n",
  			    fmfname);
  		}
+ #endif
  	}
  	if (ttyflg) {
  		rtt = tt;
***************
*** 256,269 ****
  		(void)tcsetattr(STDIN_FILENO, TCSAFLUSH, &rtt);
  	}
  
  	assert(fflg ? fm_fd >= 0 : fm_fd < 0);
! 
  	child = fork();
  	if (child < 0) {
  		warn("fork");
  		done(1);
  	}
  	if (child == 0) {
  		if (fflg) {
  			int pid;
  
--- 268,283 ----
  		(void)tcsetattr(STDIN_FILENO, TCSAFLUSH, &rtt);
  	}
  
+ #ifndef __APPLE__
  	assert(fflg ? fm_fd >= 0 : fm_fd < 0);
! #endif
  	child = fork();
  	if (child < 0) {
  		warn("fork");
  		done(1);
  	}
  	if (child == 0) {
+ #ifndef __APPLE__
  		if (fflg) {
  			int pid;
  
***************
*** 271,277 ****
  			if (ioctl(fm_fd, FILEMON_SET_PID, &pid) < 0)
  				err(1, "Cannot set filemon PID");
  		}
! 
  		doshell(argv);
  	}
  	close(slave);
--- 285,291 ----
  			if (ioctl(fm_fd, FILEMON_SET_PID, &pid) < 0)
  				err(1, "Cannot set filemon PID");
  		}
! #endif
  		doshell(argv);
  	}
  	close(slave);
***************
*** 398,406 ****
--- 412,425 ----
  static void
  usage(void)
  {
+ #ifndef __APPLE__
  	(void)fprintf(stderr,
  	    "usage: script [-aeFfkpqrw] [-t time] [file [command ...]]\n");
+ #else
  	(void)fprintf(stderr,
+ 	    "usage: script [-aeFkpqrw] [-t time] [file [command ...]]\n");
+ #endif
+ 	(void)fprintf(stderr,
  	    "       script -p [-deq] [-T fmt] [file]\n");
  	exit(1);
  }
***************
*** 464,473 ****
--- 483,494 ----
  			    ctime(&tvec));
  		}
  		(void)printf("\nScript done, output file is %s\n", fname);
+ #ifndef __APPLE__
  		if (fflg) {
  			(void)printf("Filemon done, output file is %s\n",
  			    fmfname);
  		}
+ #endif
  	}
  	(void)fclose(fscript);
  	(void)close(master);
