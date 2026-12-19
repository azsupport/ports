# textproc/manticore32-columnar of azsupport/ports (aZ, 16.11.2026: Manticore Search 14
# and the current line with embeddings; 20.11.2026: the line 32 in the place of 31): the
# libraries of Manticore Columnar for Manticore 32.2.16 (its submodule mcl: columnar
# 2cb6761 of 11.12.2026, the tag 14.5.10: the string reads returned the value of another row
# after a block change, accessorstr.cpp and accessormva.cpp, nothing else changed since 14.5.9;
# 28b95bc of 27.11.2026, the tag 14.5.9; after b5ffd362 of the line 31 fixes of the
# accessors: the rows of a chunk in a columnar scan, a slowdown, and of the secondary
# index (28b95bc: its cutoff lost the rows of an IN list of more than eight values or of
# a range and let excluded rows pass; aZ, 30.11.2026: taken with 32.1.15)), searchd of
# textproc/manticore32 loads them. The build: textproc/manticore-columnar/Makefile.common,
# which textproc/manticore14-columnar reads too (a slave of it until 07.12.2026, when every
# change of that port built this one again; aZ, 19:43: «конечно!» on what is common in a
# file of its own); here what the line 32 has of its own (its embeddings, hnswlib and
# crates are those of b5ffd362; its patches in files/, the distinfo and pkg-descr):
# - hnswlib 65c9db8c; the builds of the libraries plain, _avx2 and _avx512; _avx2 at the
#   level x86-64-v4 with the -march of the level (upstream: x86-64-v3, which searchd loads
#   on a CPU of the level without the AVX512-VPOPCNTDQ of _avx512;
#   files/patch-cmake_update__bundle.cmake), _avx512 -march=x86-64-v4 -mavx512vpopcntdq;
# - the dependencies of _avx2 and _avx512 (streamvbyte, FastPFOR) each built in a cache of its
#   own (19.12.2026, files/patch-cmake_update__bundle.cmake): upstream gives both one cache, and
#   the _avx2 libraries took streamvbyte or FastPFOR of the build _avx512 now and then (the
#   packages of 32.2.19 and 32.2.22 of both levels; indexer of the .deb died with SIGILL in
#   streamvbyte_delta_encode on AMD EPYC 7763, which has no AVX-512); post-stage below fails
#   the build on an instruction of AVX-512 in plain or _avx2 (files/avx512-count.awk);
# - the embeddings (candle of manticoresoftware 0051854b) without ONNX Runtime (aZ,
#   16.11.2026): upstream links a static ONNX Runtime it downloads for Linux, macOS and
#   Windows only, for the models of HuggingFace that have ONNX weights only; here the
#   cargo feature onnx is off (EMBEDDINGS_ONNX=OFF, files/patch-*: ort optional), so
#   such a model gives an error; safetensors and GGUF models (candle) and the APIs of
#   OpenAI, Voyage and Jina work.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

DISTVERSION=	14.5.10
PKGNAMESUFFIX=	32-columnar
GH_TAGNAME=	2cb6761d62f8825f4ad1285ee52784a59ff24176
MC_HNSW=	manticoresoftware:hnswlib:65c9db8c2c049c6d64318a137c553e06bc3deb5e:hnsw/freebsd-deps/hnswlib
MC_BUILDS=	plain _avx2 _avx512
MC_CMAKE_ARGS=	-DEMBEDDINGS_ONNX=OFF
CONFLICTS_INSTALL=	manticore14-columnar

CARGO_CRATES=	accelerate-src-0.3.2 \
		adler2-2.0.1 \
		aho-corasick-1.1.5 \
		allocator-api2-0.2.21 \
		android_system_properties-0.1.6 \
		anyhow-1.0.104 \
		approx-0.5.1 \
		atomic-waker-1.1.2 \
		atty-0.2.14 \
		autocfg-1.5.1 \
		base16ct-0.2.0 \
		base64-0.13.1 \
		base64-0.22.1 \
		base64-0.23.1 \
		bindgen_cuda-0.1.6 \
		bit-set-0.8.0 \
		bit-vec-0.8.0 \
		bitflags-1.3.2 \
		bitflags-2.13.1 \
		block-0.1.6 \
		block-buffer-0.10.4 \
		block2-0.6.2 \
		bumpalo-3.20.3 \
		bytemuck-1.25.2 \
		bytemuck_derive-1.12.0 \
		byteorder-1.5.0 \
		bytes-1.12.1 \
		cbindgen-0.26.0 \
		cc-1.4.4 \
		cfg-if-1.0.4 \
		cfg_aliases-0.2.2 \
		chacha20-0.10.2 \
		chrono-0.4.45 \
		clap-3.2.25 \
		clap_lex-0.2.4 \
		console-0.15.11 \
		core-foundation-0.9.4 \
		core-foundation-sys-0.8.7 \
		core-graphics-types-0.1.3 \
		cpufeatures-0.2.17 \
		cpufeatures-0.3.1 \
		crc32fast-1.5.1 \
		crossbeam-deque-0.8.7 \
		crossbeam-epoch-0.9.20 \
		crossbeam-utils-0.8.22 \
		crunchy-0.2.4 \
		crypto-common-0.1.7 \
		cudarc-0.17.8 \
		cudarc-0.19.9 \
		darling-0.14.4 \
		darling-0.20.11 \
		darling_core-0.14.4 \
		darling_core-0.20.11 \
		darling_macro-0.14.4 \
		darling_macro-0.20.11 \
		derive_builder-0.12.0 \
		derive_builder-0.20.2 \
		derive_builder_core-0.12.0 \
		derive_builder_core-0.20.2 \
		derive_builder_macro-0.12.0 \
		derive_builder_macro-0.20.2 \
		digest-0.10.7 \
		directories-5.0.1 \
		dirs-5.0.1 \
		dirs-sys-0.4.1 \
		dispatch2-0.3.1 \
		displaydoc-0.2.7 \
		dyn-stack-0.13.2 \
		dyn-stack-macros-0.1.3 \
		either-1.18.0 \
		encode_unicode-1.0.0 \
		enum-as-inner-0.6.1 \
		equivalent-1.0.2 \
		errno-0.3.14 \
		esaxx-rs-0.1.10 \
		fancy-regex-0.17.0 \
		fastrand-2.5.0 \
		filetime-0.2.29 \
		find-msvc-tools-0.1.11 \
		flate2-1.1.10 \
		float8-0.6.1 \
		float8-0.7.0 \
		fnv-1.0.7 \
		foldhash-0.2.0 \
		foreign-types-0.5.0 \
		foreign-types-macros-0.2.4 \
		foreign-types-shared-0.3.1 \
		form_urlencoded-1.2.2 \
		futures-channel-0.3.34 \
		futures-core-0.3.34 \
		futures-io-0.3.34 \
		futures-sink-0.3.34 \
		futures-task-0.3.34 \
		futures-util-0.3.34 \
		gemm-0.18.2 \
		gemm-0.19.0 \
		gemm-c32-0.18.2 \
		gemm-c32-0.19.0 \
		gemm-c64-0.18.2 \
		gemm-c64-0.19.0 \
		gemm-common-0.18.2 \
		gemm-common-0.19.0 \
		gemm-f16-0.18.2 \
		gemm-f16-0.19.0 \
		gemm-f32-0.18.2 \
		gemm-f32-0.19.0 \
		gemm-f64-0.18.2 \
		gemm-f64-0.19.0 \
		generic-array-0.14.7 \
		getrandom-0.2.17 \
		getrandom-0.3.4 \
		getrandom-0.4.3 \
		getset-0.1.7 \
		glob-0.3.4 \
		half-2.7.1 \
		hashbrown-0.12.3 \
		hashbrown-0.16.1 \
		hashbrown-0.17.1 \
		heck-0.4.1 \
		heck-0.5.0 \
		hermit-abi-0.1.19 \
		hermit-abi-0.5.3 \
		hmac-sha256-1.1.14 \
		http-1.5.0 \
		http-body-1.1.0 \
		http-body-util-0.1.5 \
		httparse-1.10.1 \
		hyper-1.11.1 \
		hyper-rustls-0.27.9 \
		hyper-util-0.1.20 \
		iana-time-zone-0.1.65 \
		iana-time-zone-haiku-0.1.2 \
		icu_collections-2.3.0 \
		icu_locale_core-2.3.0 \
		icu_normalizer-2.3.0 \
		icu_normalizer_data-2.3.0 \
		icu_properties-2.3.0 \
		icu_properties_data-2.3.0 \
		icu_provider-2.3.1 \
		ident_case-1.0.1 \
		idna-1.1.0 \
		idna_adapter-1.2.2 \
		indexmap-1.9.3 \
		indexmap-2.14.1 \
		indicatif-0.17.11 \
		intel-mkl-src-0.8.1 \
		intel-mkl-tool-0.8.1 \
		ipnet-2.12.1 \
		itertools-0.11.0 \
		itertools-0.12.1 \
		itoa-1.0.18 \
		js-sys-0.3.104 \
		lazy_static-1.5.0 \
		libc-0.2.189 \
		libloading-0.8.9 \
		libloading-0.9.0 \
		libm-0.2.16 \
		libredox-0.1.23 \
		linux-raw-sys-0.12.1 \
		litemap-0.8.3 \
		log-0.4.34 \
		lru-slab-0.1.2 \
		lzma-rust2-0.15.8 \
		macro_rules_attribute-0.2.3 \
		macro_rules_attribute-proc_macro-0.2.3 \
		malloc_buf-0.0.6 \
		matrixmultiply-0.3.11 \
		memchr-2.8.3 \
		memmap2-0.9.11 \
		metal-0.29.0 \
		minimal-lexical-0.2.1 \
		miniz_oxide-0.9.1 \
		mio-1.2.2 \
		monostate-0.1.18 \
		monostate-impl-0.1.18 \
		ndarray-0.16.1 \
		ndarray-0.17.2 \
		nom-7.1.3 \
		num-0.4.3 \
		num-bigint-0.4.8 \
		num-complex-0.4.6 \
		num-integer-0.1.47 \
		num-iter-0.1.46 \
		num-rational-0.4.2 \
		num-traits-0.2.19 \
		num_cpus-1.17.0 \
		number_prefix-0.4.0 \
		objc-0.2.7 \
		objc2-0.6.4 \
		objc2-core-foundation-0.3.2 \
		objc2-encode-4.1.0 \
		objc2-foundation-0.3.2 \
		objc2-metal-0.3.2 \
		oci-spec-0.6.7 \
		ocipkg-0.2.9 \
		once_cell-1.21.4 \
		onig-6.5.3 \
		onig_sys-69.9.3 \
		option-ext-0.2.0 \
		ort-2.0.0-rc.13 \
		ort-sys-2.0.0-rc.13 \
		os_str_bytes-6.6.1 \
		paste-1.0.15 \
		pastey-0.2.3 \
		percent-encoding-2.3.2 \
		pin-project-lite-0.2.17 \
		pkg-config-0.3.34 \
		portable-atomic-1.15.0 \
		portable-atomic-util-0.2.7 \
		potential_utf-0.1.6 \
		ppv-lite86-0.2.21 \
		proc-macro2-1.0.107 \
		pulp-0.21.5 \
		pulp-0.22.3 \
		pulp-wasm-simd-flag-0.1.1 \
		quinn-0.11.11 \
		quinn-proto-0.11.17 \
		quinn-udp-0.5.15 \
		quote-1.0.47 \
		r-efi-5.3.0 \
		r-efi-6.0.0 \
		rand-0.8.8 \
		rand-0.9.5 \
		rand-0.10.2 \
		rand_chacha-0.3.1 \
		rand_chacha-0.9.0 \
		rand_core-0.6.4 \
		rand_core-0.9.5 \
		rand_core-0.10.1 \
		rand_distr-0.5.1 \
		rand_pcg-0.10.2 \
		raw-cpuid-11.6.0 \
		rawpointer-0.2.1 \
		rayon-1.12.0 \
		rayon-cond-0.3.0 \
		rayon-core-1.13.0 \
		reborrow-0.5.5 \
		redox_users-0.4.6 \
		regex-1.13.1 \
		regex-automata-0.4.18 \
		regex-syntax-0.8.11 \
		reqwest-0.12.28 \
		ring-0.17.14 \
		rustc-hash-2.1.3 \
		rustix-1.1.4 \
		rustls-0.23.43 \
		rustls-pki-types-1.15.1 \
		rustls-webpki-0.103.15 \
		rustversion-1.0.23 \
		ryu-1.0.23 \
		safetensors-0.4.5 \
		safetensors-0.7.0 \
		same-file-1.0.6 \
		seq-macro-0.3.6 \
		serde-1.0.229 \
		serde_core-1.0.229 \
		serde_derive-1.0.229 \
		serde_json-1.0.151 \
		serde_plain-1.0.2 \
		serde_spanned-0.6.9 \
		serde_urlencoded-0.7.1 \
		sha2-0.10.9 \
		shlex-2.0.1 \
		simd-adler32-0.3.10 \
		slab-0.4.12 \
		smallvec-1.16.0 \
		socket2-0.6.5 \
		socks-0.3.4 \
		spm_precompiled-0.1.4 \
		stable_deref_trait-1.2.1 \
		strsim-0.10.0 \
		strsim-0.11.1 \
		strum-0.26.3 \
		strum_macros-0.26.4 \
		subtle-2.6.1 \
		syn-1.0.109 \
		syn-2.0.119 \
		syn-3.0.4 \
		sync_wrapper-1.0.2 \
		synstructure-0.13.2 \
		sysctl-0.6.0 \
		tar-0.4.46 \
		tempfile-3.27.0 \
		termcolor-1.4.1 \
		textwrap-0.16.2 \
		thiserror-1.0.69 \
		thiserror-2.0.20 \
		thiserror-impl-1.0.69 \
		thiserror-impl-2.0.20 \
		tinystr-0.8.4 \
		tinyvec-1.12.0 \
		tinyvec_macros-0.1.1 \
		tokenizers-0.15.2 \
		tokio-1.53.1 \
		tokio-rustls-0.26.4 \
		toml-0.5.11 \
		toml-0.8.23 \
		toml_datetime-0.6.11 \
		toml_edit-0.22.27 \
		toml_write-0.1.2 \
		tower-0.5.3 \
		tower-http-0.6.11 \
		tower-layer-0.3.3 \
		tower-service-0.3.3 \
		tracing-0.1.44 \
		tracing-attributes-0.1.31 \
		tracing-core-0.1.36 \
		try-lock-0.2.5 \
		typed-path-0.12.3 \
		typenum-1.20.1 \
		ug-0.5.0 \
		ug-cuda-0.5.0 \
		ug-metal-0.5.0 \
		unicode-ident-1.0.24 \
		unicode-normalization-alignments-0.1.12 \
		unicode-segmentation-1.13.3 \
		unicode-width-0.2.2 \
		unicode_categories-0.1.1 \
		untrusted-0.9.0 \
		ureq-2.12.1 \
		ureq-3.4.0 \
		ureq-proto-0.6.1 \
		url-2.5.8 \
		utf8-zero-0.8.1 \
		utf8_iter-1.0.4 \
		uuid-1.26.0 \
		version_check-0.9.5 \
		walkdir-2.5.0 \
		want-0.3.1 \
		wasi-0.11.1+wasi-snapshot-preview1 \
		wasip2-1.0.4+wasi-0.2.12 \
		wasm-bindgen-0.2.127 \
		wasm-bindgen-futures-0.4.77 \
		wasm-bindgen-macro-0.2.127 \
		wasm-bindgen-macro-support-0.2.127 \
		wasm-bindgen-shared-0.2.127 \
		web-sys-0.3.104 \
		web-time-1.1.0 \
		webpki-roots-0.26.11 \
		webpki-roots-1.0.9 \
		winapi-0.3.9 \
		winapi-i686-pc-windows-gnu-0.4.0 \
		winapi-util-0.1.11 \
		winapi-x86_64-pc-windows-gnu-0.4.0 \
		windows-core-0.62.2 \
		windows-implement-0.60.2 \
		windows-interface-0.59.3 \
		windows-link-0.2.1 \
		windows-result-0.4.1 \
		windows-strings-0.5.1 \
		windows-sys-0.48.0 \
		windows-sys-0.52.0 \
		windows-sys-0.59.0 \
		windows-sys-0.61.2 \
		windows-targets-0.48.5 \
		windows-targets-0.52.6 \
		windows_aarch64_gnullvm-0.48.5 \
		windows_aarch64_gnullvm-0.52.6 \
		windows_aarch64_msvc-0.48.5 \
		windows_aarch64_msvc-0.52.6 \
		windows_i686_gnu-0.48.5 \
		windows_i686_gnu-0.52.6 \
		windows_i686_gnullvm-0.52.6 \
		windows_i686_msvc-0.48.5 \
		windows_i686_msvc-0.52.6 \
		windows_x86_64_gnu-0.48.5 \
		windows_x86_64_gnu-0.52.6 \
		windows_x86_64_gnullvm-0.48.5 \
		windows_x86_64_gnullvm-0.52.6 \
		windows_x86_64_msvc-0.48.5 \
		windows_x86_64_msvc-0.52.6 \
		winnow-0.7.15 \
		wit-bindgen-0.57.1 \
		writeable-0.6.4 \
		xattr-1.6.1 \
		yoke-0.7.5 \
		yoke-0.8.3 \
		yoke-derive-0.7.5 \
		yoke-derive-0.8.2 \
		zerocopy-0.8.56 \
		zerocopy-derive-0.8.56 \
		zerofrom-0.1.8 \
		zerofrom-derive-0.1.7 \
		zeroize-1.9.0 \
		zerotrie-0.2.5 \
		zerovec-0.11.8 \
		zerovec-derive-0.11.6 \
		zip-7.2.0 \
		zlib-rs-0.6.7 \
		zmij-1.0.23 \
		hf-hub@git+https://github.com/huggingface/hf-hub.git?rev=ac22200ea0b5af4d8c362f699be0340647b19060\#ac22200ea0b5af4d8c362f699be0340647b19060 \
		candle-core,candle-kernels,candle-metal-kernels,candle-nn,candle-transformers,candle-ug@git+https://github.com/manticoresoftware/candle.git?rev=0051854b382cc83e2bbea3f1ce6ac6488c655695\#0051854b382cc83e2bbea3f1ce6ac6488c655695

.include "${.CURDIR:H}/manticore-columnar/Makefile.common"

# no instruction of AVX-512 in the builds plain and _avx2 (files/avx512-count.awk: the number of
# them and of all): searchd loads _avx2 on a CPU with AVX2 and without AVX-512 (or without its
# VPOPCNTDQ), where one stops it with SIGILL; the embeddings (Rust) choose their code by the
# CPU at run time
post-stage:
	@bad=""; for f in ${STAGEDIR}${DATADIR}/modules/lib_manticore_*.so; do \
		case $${f##*/} in *_avx512.so|lib_manticore_knn_embeddings.so) continue ;; esac; \
		set -- $$(${LOCALBASE}/llvm${AZBSD_CLANG}/bin/llvm-objdump -d $${f} | ${AWK} -f ${FILESDIR}/avx512-count.awk); \
		${ECHO_MSG} "===>   $${f##*/}: $${1:-?} instructions of AVX-512 of $${2:-?}"; \
		[ "$${1:-x}" = 0 ] && [ "$${2:-0}" -gt 0 ] || bad="$${bad} $${f##*/}"; \
	done; \
	if [ -n "$${bad}" ]; then ${ECHO_MSG} "===>   AVX-512 (or no code read) in builds for CPUs without it:$${bad}"; exit 1; fi
.include <bsd.port.mk>
