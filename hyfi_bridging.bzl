load("//build/bazel_common_rules/dist:dist.bzl", "copy_to_dist_dir")
load("//build/kernel/kleaf:kernel.bzl", "ddk_module")

_copts = [
    "-Werror",
    "-Wall",
    "-Wno-error=implicit-fallthrough",
    "-Wno-unused-but-set-variable",
    "-DHYFI_DISABLE_SSDK_SUPPORT=1",
    "-DDISABLE_APS_HOOKS=1",
    "-DHYFI_BRIDGE_EMESH_ENABLE",
    "-DHYFI_NF_DEBUG_LEVEL=1",
    "-DHYFI_MC_DEBUG_LEVEL=1",
    "-DDISABLE_SSDK_SUPPORT=1",
    "-DHYBRID_MC_MLD=1",
]

_includes = [
    "hyfi-multicast",
    "hyfi-netfilter",
]

def define_module_variants():
    targets = ["sdxkova", "sdxkova.cpe.wkk"]
    variants = ["debug-defconfig", "perf-defconfig"]
    for target in targets:
        for variant in variants:
            _define_modules(target, variant)

def _define_modules(target, variant):

    ddk_module(
        name = "{}_{}_hyfi_bridging".format(target, variant),
        out = "hyfi-bridging.ko",
        srcs = [
           "hyfi-multicast/br_private.h",
           "hyfi-multicast/mc_api.h",
           "hyfi-multicast/mc_ecm.h",
           "hyfi-multicast/mc_forward.h",
           "hyfi-multicast/mc_netfilter.h",
           "hyfi-multicast/mc_netlink.h",
           "hyfi-multicast/mc_private.h",
           "hyfi-multicast/mc_snooping.h",
           "hyfi-netfilter/hyfi_aggr.h",
           "hyfi-netfilter/hyfi_aggr_types.h",
           "hyfi-netfilter/hyfi_api.h",
           "hyfi-netfilter/hyfi_bridge.h",
           "hyfi-netfilter/hyfi_ecm.h",
           "hyfi-netfilter/hyfi_fdb.h",
           "hyfi-netfilter/hyfi_filters.h",
           "hyfi-netfilter/hyfi_hash.h",
           "hyfi-netfilter/hyfi_hatbl.h",
           "hyfi-netfilter/hyfi_hdtbl.h",
           "hyfi-netfilter/hyfi_netfilter.h",
           "hyfi-netfilter/hyfi_netlink.h",
           "hyfi-netfilter/hyfi_notify.h",
           "hyfi-netfilter/hyfi_osdep.h",
           "hyfi-netfilter/hyfi_seamless.h",
           "hyfi-netfilter/queue.h",
           "hyfi-netfilter/hyfi_main.c",
           "hyfi-netfilter/hyfi_bridge.c",
           "hyfi-netfilter/hyfi_netfilter.c",
           "hyfi-netfilter/hyfi_netlink.c",
           "hyfi-netfilter/hyfi_fdb.c",
           "hyfi-netfilter/hyfi_notify.c",
           "hyfi-netfilter/hyfi_seamless.c",
           "hyfi-multicast/mc_main.c",
           "hyfi-multicast/mc_netlink.c",
           "hyfi-multicast/mc_netfilter.c",
           "hyfi-multicast/mc_snooping.c",
           "hyfi-multicast/mc_forward.c",
        ],
        includes = _includes + ["."],
        copts = _copts,
        conditional_srcs = {
            "CONFIG_DISABLE_APS_HOOKS": {
                False: [
                    "hyfi-netfilter/hyfi_hatbl.c",
                    "hyfi-netfilter/hyfi_hdtbl.c",
                    "hyfi-netfilter/hyfi_aggr.c",
                    "hyfi-netfilter/hyfi_ecm.c",
                    "hyfi-multicast/mc_ecm.c",
                ],
            },
        },
        kernel_build = "//msm-kernel:{}_{}".format(target, variant),
        deps = [
            "//msm-kernel:all_headers",
            "//build_dir/target-aarch64_cortex-a53_musl/linux-sdx85/emesh-sp-1.0:{}_{}_emesh_sp".format(target, variant),
            "//build_dir/target-aarch64_cortex-a53_musl/linux-sdx85/emesh-sp-1.0:emesh_sp_headers",
        ],
        visibility = ["//visibility:public"],
    )

    copy_to_dist_dir(
        name = "{}_{}_hyfi_bridging_dist".format(target, variant),
        data = [":{}_{}_hyfi_bridging".format(target, variant)],
        dist_dir = "out/target/product/{}/dlkm/lib/modules/".format(target),
        flat = True,
        wipe_dist_dir = False,
        allow_duplicate_filenames = False,
        mode_overrides = {"**/*": "644"},
        log = "info",
    )

def define_hyfi_bridging():
    define_module_variants()
