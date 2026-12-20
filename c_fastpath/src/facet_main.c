#include "facet_types.h"
#include "facet_math.h"
#include "facet_mesh.h"
#include "facet_bsp.h"
#include "facet_bvh.h"
#include "facet_stl.h"
#include "facet_obj.h"
#include "facet_primitives.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <time.h>
#include <sys/stat.h>
#ifdef _WIN32
#include <direct.h>
#endif

static void print_usage(const char* prog) {
    printf("Facet: Verified 3D Constructive Solid Geometry Engine\n");
    printf("Usage:\n");
    printf("  %s info <mesh.stl>              Inspect mesh geometry and manifold topology\n", prog);
    printf("  %s convert <in.stl> <out.obj>    Convert between STL and Wavefront OBJ\n", prog);
    printf("  %s demo <output_dir>             Generate procedural test solids (cube, gear, cylinder)\n", prog);
}

static bool prepare_demo_directory(const char* path) {
#ifdef _WIN32
    int status = _mkdir(path);
#else
    int status = mkdir(path, 0777);
#endif
    if (status == 0) return true;
    if (errno == EEXIST) {
        struct stat info;
        if (stat(path, &info) == 0) {
#ifdef _WIN32
            if ((info.st_mode & _S_IFMT) == _S_IFDIR) return true;
#else
            if (S_ISDIR(info.st_mode)) return true;
#endif
            errno = ENOTDIR;
        }
    }
    fprintf(stderr, "Cannot prepare demo output directory: %s: %s\n", path, strerror(errno));
    return false;
}

static bool write_demo_mesh(const char* directory, const char* filename,
                            const char* label, FacetMesh* mesh) {
    int length = snprintf(NULL, 0, "%s/%s", directory, filename);
    char* path = length < 0 ? NULL : malloc((size_t)length + 1);
    bool ok = false;
    if (path) {
        snprintf(path, (size_t)length + 1, "%s/%s", directory, filename);
        ok = facet_stl_write_binary(mesh, path, label);
    }
    facet_mesh_free(mesh);
    if (!ok) {
        fprintf(stderr, "Failed to generate %s in %s\n", filename, directory);
    } else {
        printf("Generated: %s\n", path);
    }
    free(path);
    return ok;
}

int main(int argc, char** argv) {
    if (argc < 2) {
        print_usage(argv[0]);
        return 1;
    }

    const char* cmd = argv[1];
    if (strcmp(cmd, "-h") == 0 || strcmp(cmd, "--help") == 0) {
        print_usage(argv[0]);
        return 0;
    }

    if (strcmp(cmd, "info") == 0) {
        if (argc < 3) {
            printf("Error: Missing input file\n");
            return 1;
        }
        FacetMesh* m = facet_stl_read(argv[2]);
        if (!m) {
            printf("Failed to load STL file: %s\n", argv[2]);
            return 1;
        }

        FacetAABB aabb = facet_mesh_compute_aabb(m);
        int32_t chi = 0;
        bool is_manifold = facet_mesh_validate_manifold(m, &chi);

        printf("Mesh Summary: %s\n", argv[2]);
        printf("  Vertices: %zu\n", m->vertex_count);
        printf("  Triangles: %zu\n", m->index_count / 3);
        printf("  Bounding Box: [%.3f, %.3f, %.3f] to [%.3f, %.3f, %.3f]\n",
            aabb.min_pt.x, aabb.min_pt.y, aabb.min_pt.z,
            aabb.max_pt.x, aabb.max_pt.y, aabb.max_pt.z);
        printf("  Euler Characteristic: %d\n", chi);
        printf("  Manifold Topology: %s\n", is_manifold ? "VALID (Closed 2-Manifold)" : "INVALID/NON-MANIFOLD");

        facet_mesh_free(m);
        return 0;
    }

    if (strcmp(cmd, "convert") == 0) {
        if (argc < 4) {
            printf("Error: Missing arguments for convert <in.stl> <out.obj>\n");
            return 1;
        }
        FacetMesh* m = facet_stl_read(argv[2]);
        if (!m) {
            printf("Failed to read input mesh: %s\n", argv[2]);
            return 1;
        }
        errno = 0;
        bool ok = facet_obj_write(m, argv[3]);
        int write_errno = errno;
        facet_mesh_free(m);
        if (ok) {
            printf("Successfully converted %s -> %s\n", argv[2], argv[3]);
            return 0;
        }
        if (write_errno != 0) {
            fprintf(stderr, "Failed to write output mesh: %s: %s\n", argv[3], strerror(write_errno));
        } else {
            fprintf(stderr, "Failed to write output mesh: %s\n", argv[3]);
        }
        return 1;
    }

    if (strcmp(cmd, "demo") == 0) {
        const char* out_dir = (argc >= 3) ? argv[2] : ".";
        if (!prepare_demo_directory(out_dir)) return 1;
        if (!write_demo_mesh(out_dir, "cube.stl", "Facet Demo Cube",
                             facet_primitive_cube(10.0, 10.0, 10.0)) ||
            !write_demo_mesh(out_dir, "cylinder.stl", "Facet Demo Cylinder",
                             facet_primitive_cylinder(5.0, 20.0, 32)) ||
            !write_demo_mesh(out_dir, "gear.stl", "Facet Demo Gear",
                             facet_primitive_gear(15.0, 5.0, 16, 3.0, 1.0))) {
            return 1;
        }

        return 0;
    }

    fprintf(stderr, "Unknown command: %s (use --help for usage)\n", cmd);
    return 1;
}
