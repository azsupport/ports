/* SPDX-License-Identifier: BSD-2-Clause */
/* Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD) */
/*
 * d-gcrypt: Libgcrypt (security/libgcrypt: the crypto of LibVNCServer, net/libvncserver): the
 * hashes and ciphers of its own code over 64 MB (MD5 and SHA-1 of the authentication and the
 * WebSockets of VNC, SHA-2, AES in CBC and GCM, ChaCha20-Poly1305, 3DES), the DES of the VNC
 * authentication one challenge at a time (open, key, encrypt, close), the modular
 * exponentiation of a Diffie-Hellman of 2048 bits (the Apple authentication of VNC) and RSA
 * 2048 signatures (S-expressions, MPI).
 */
#include <gcrypt.h>
#include "lb.h"

#define MB64 (64u << 20)

static unsigned char *buf, *out;

static void
die(const char *what, gcry_error_t e)
{
	fprintf(stderr, "%s: %s\n", what, gcry_strerror(e));
	exit(1);
}

static void
hash(const char *name, int algo, int n)
{
	unsigned char d[64];
	double t = lb_now();
	int i;

	for (i = 0; i < n; i++) {
		gcry_md_hash_buffer(algo, d, buf, MB64);
		LB_KEEP(d[0]);
	}
	lb_out(name, t);
}

static void
cipher(const char *name, int algo, int mode, size_t klen, size_t ivlen, int n, size_t size)
{
	gcry_cipher_hd_t h;
	unsigned char key[32], iv[16], tag[16];
	gcry_error_t e;
	double t;
	int i;

	memset(key, 0x5a, sizeof(key));
	memset(iv, 0xa5, sizeof(iv));
	if ((e = gcry_cipher_open(&h, algo, mode, 0)) != 0 || (e = gcry_cipher_setkey(h, key, klen)) != 0)
		die(name, e);
	t = lb_now();
	for (i = 0; i < n; i++) {
		if ((e = gcry_cipher_setiv(h, iv, ivlen)) != 0)
			die(name, e);
		if ((e = gcry_cipher_encrypt(h, out, size, buf, size)) != 0)
			die(name, e);
		if (mode == GCRY_CIPHER_MODE_GCM || mode == GCRY_CIPHER_MODE_POLY1305)
			gcry_cipher_gettag(h, tag, 16);
		LB_KEEP(out[size - 1]);
	}
	lb_out(name, t);
	gcry_cipher_close(h);
}

int
main(void)
{
	/* the group of RFC 3526 (2048 bits), the prime of a Diffie-Hellman */
	static const char p2048[] =
	    "FFFFFFFFFFFFFFFFC90FDAA22168C234C4C6628B80DC1CD129024E088A67CC74020BBEA63B139B22514A08798E3404DD"
	    "EF9519B3CD3A431B302B0A6DF25F14374FE1356D6D51C245E485B576625E7EC6F44C42E9A637ED6B0BFF5CB6F406B7ED"
	    "EE386BFB5A899FA5AE9F24117C4B1FE649286651ECE45B3DC2007CB8A163BF0598DA48361C55D39A69163FA8FD24CF5F"
	    "83655D23DCA3AD961C62F356208552BB9ED529077096966D670C354E4ABC9804F1746C08CA18217C32905E462E36CE3B"
	    "E39E772C180E86039B2783A2EC07A28FB5C55DF06F4C52C9DE2BCBF6955817183995497CEA956AE515D2261898FA0510"
	    "15728E5A8AACAA68FFFFFFFFFFFFFFFF";
	gcry_mpi_t p, g, x, r;
	gcry_sexp_t key, pub, sec, data, sig;
	gcry_cipher_hd_t h;
	unsigned char k8[8], ch[16], o16[16];
	gcry_error_t e;
	double t;
	size_t i;
	int j;

	if (gcry_check_version(NULL) == NULL)
		return 1;
	gcry_control(GCRYCTL_DISABLE_SECMEM, 0);
	gcry_control(GCRYCTL_INITIALIZATION_FINISHED, 0);
	buf = malloc(MB64);
	out = malloc(MB64);
	if (buf == NULL || out == NULL)
		return 1;
	for (i = 0; i < MB64; i += 8) {
		uint64_t v = lb_rand();
		memcpy(buf + i, &v, 8);
	}

	hash("md5 4x64MB", GCRY_MD_MD5, 4);
	hash("sha1 4x64MB", GCRY_MD_SHA1, 4);
	hash("sha256 4x64MB", GCRY_MD_SHA256, 4);
	hash("sha512 3x64MB", GCRY_MD_SHA512, 3);
	cipher("aes128-cbc encrypt 6x64MB", GCRY_CIPHER_AES128, GCRY_CIPHER_MODE_CBC, 16, 16, 6, MB64);
	cipher("aes256-gcm encrypt 8x64MB", GCRY_CIPHER_AES256, GCRY_CIPHER_MODE_GCM, 32, 12, 8, MB64);
	cipher("chacha20-poly1305 encrypt 6x64MB", GCRY_CIPHER_CHACHA20, GCRY_CIPHER_MODE_POLY1305, 32, 12, 6, MB64);
	cipher("3des-cbc encrypt 1x16MB", GCRY_CIPHER_3DES, GCRY_CIPHER_MODE_CBC, 24, 8, 1, MB64 / 4);

	/* the VNC authentication: DES-ECB of a challenge of 16 bytes, a handle each */
	memset(k8, 0x3c, sizeof(k8));
	memset(ch, 0x77, sizeof(ch));
	t = lb_now();
	for (j = 0; j < 300000; j++) {
		k8[0] = (unsigned char)j;
		if ((e = gcry_cipher_open(&h, GCRY_CIPHER_DES, GCRY_CIPHER_MODE_ECB, 0)) != 0)
			die("des", e);
		e = gcry_cipher_setkey(h, k8, 8);
		if (e != 0 && gcry_err_code(e) != GPG_ERR_WEAK_KEY)
			die("des key", e);
		if ((e = gcry_cipher_encrypt(h, o16, 16, ch, 16)) != 0)
			die("des", e);
		LB_KEEP(o16[3]);
		gcry_cipher_close(h);
	}
	lb_out("des-ecb vnc challenge, open setkey encrypt close x300000", t);

	/* a Diffie-Hellman of 2048 bits: g^x mod p, x of 256 bits */
	if ((e = gcry_mpi_scan(&p, GCRYMPI_FMT_HEX, p2048, 0, NULL)) != 0)
		die("mpi", e);
	g = gcry_mpi_set_ui(NULL, 2);
	x = gcry_mpi_new(256);
	r = gcry_mpi_new(2048);
	t = lb_now();
	for (j = 0; j < 1000; j++) {
		gcry_mpi_randomize(x, 256, GCRY_WEAK_RANDOM);
		gcry_mpi_powm(r, g, x, p);
		LB_KEEP(gcry_mpi_get_nbits(r));
	}
	lb_out("dh 2048 powm (exponent 256 bits) x1000", t);

	/* RSA 2048: a key once (not timed), then signatures and verifications */
	if ((e = gcry_sexp_build(&key, NULL, "(genkey (rsa (nbits 4:2048)))")) != 0 ||
	    (e = gcry_pk_genkey(&pub, key)) != 0)
		die("rsa key", e);
	sec = gcry_sexp_find_token(pub, "private-key", 0);
	sig = gcry_sexp_find_token(pub, "public-key", 0);
	gcry_sexp_release(key);
	key = sig;
	if ((e = gcry_sexp_build(&data, NULL, "(data (flags pkcs1) (hash sha256 %b))", 32, buf)) != 0)
		die("rsa data", e);
	t = lb_now();
	for (j = 0; j < 100; j++) {
		if ((e = gcry_pk_sign(&sig, data, sec)) != 0)
			die("rsa sign", e);
		gcry_sexp_release(sig);
	}
	lb_out("rsa 2048 sign pkcs1 x100", t);
	gcry_pk_sign(&sig, data, sec);
	t = lb_now();
	for (j = 0; j < 6000; j++)
		if ((e = gcry_pk_verify(sig, data, key)) != 0)
			die("rsa verify", e);
	lb_out("rsa 2048 verify pkcs1 x6000", t);
	gcry_sexp_release(sig);
	gcry_sexp_release(data);
	gcry_sexp_release(sec);
	gcry_sexp_release(key);
	gcry_sexp_release(pub);
	gcry_mpi_release(p);
	gcry_mpi_release(g);
	gcry_mpi_release(x);
	gcry_mpi_release(r);
	return 0;
}
