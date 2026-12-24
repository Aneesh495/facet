#include "facet_stl.h"
#include "facet_obj.h"
#include "facet_primitives.h"
#include "facet_mesh.h"
#include <stdio.h>
#include <assert.h>

void run_test_io(void) {
    printf("[TEST] Running STL and Wavefront OBJ IO Tests...\n");

    FacetMesh* cyl = facet_primitive_cylinder(2.0, 5.0, 16);
    const char* tmp_stl = "/tmp/facet_test_io.stl";
    const char* tmp_obj = "/tmp/facet_test_io.obj";

    bool ok_stl = facet_stl_write_binary(cyl, tmp_stl, "Test Cylinder");
    assert(ok_stl == true);

    FacetMesh* read_stl = facet_stl_read(tmp_stl);
    assert(read_stl != NULL);
    assert(read_stl->index_count == cyl->index_count);

    assert(facet_stl_write_ascii(cyl, tmp_stl, "Test Cylinder"));
#ifdef __linux__
    FILE* full = fopen("/dev/full", "w");
    if (full) {
        fclose(full);
        assert(!facet_stl_write_ascii(cyl, "/dev/full", "Test Cylinder"));
    }
#endif

    bool ok_obj = facet_obj_write(cyl, tmp_obj);
    assert(ok_obj == true);

    FacetMesh* read_obj = facet_obj_read(tmp_obj);
    assert(read_obj != NULL);
    assert(read_obj->vertex_count == cyl->vertex_count);

    // All three standard OBJ index spellings describe the same valid triangle.
    FILE* indexed_obj = fopen(tmp_obj, "w");
    assert(indexed_obj != NULL);
    assert(fputs("v 0 0 0\nv 1 0 0\nv 0 1 0\n"
                 "vt 0 0\nvt 1 0\nvt 0 1\nvn 0 0 1\n"
                 "f 1/1 2/2 3/3\n"
                 "f 1//1 2//1 3//1\n"
                 "f 1/1/1 2/2/1 3/3/1 # textured triangle\n"
                 "f -3/-3/-1 -2/-2/-1 -1/-1/-1 # relative triangle\n"
                 "f -3//-1 2//1 -1//-1 # mixed relative triangle\n"
                 "f -4 -2 -1\n"
                 "f 0 2 3\n"
                 "f -0 -2 -1\n"
                 "f -99999999999999999999999999 -2 -1\n", indexed_obj) != EOF);
    assert(fclose(indexed_obj) == 0);
    FacetMesh* indexed = facet_obj_read(tmp_obj);
    assert(indexed != NULL);
    assert(indexed->vertex_count == 3);
    assert(indexed->index_count == 15);
    for (size_t i = 0; i < 15; ++i) {
        assert(indexed->indices[i] == i % 3);
    }
    facet_mesh_free(indexed);

    // A malformed vertex cannot be skipped: subsequent face indices
    // would refer to different positions. Nonfinite geometry is invalid.
    const char* invalid_vertices[] = {"v nan 0 0\n", "v 0 inf 0\n",
                                     "v 0 0 1e999\n", "v malformed\n"};
    for (size_t j = 0; j < sizeof(invalid_vertices)/sizeof(invalid_vertices[0]); ++j) {
        FILE* malformed = fopen(tmp_obj, "w");
        assert(malformed != NULL);
        assert(fputs(invalid_vertices[j], malformed) != EOF);
        assert(fputs("v 0 0 0\nv 1 0 0\nv 0 1 0\nf 1 2 3\n", malformed) != EOF);
        assert(fclose(malformed) == 0);
        assert(facet_obj_read(tmp_obj) == NULL);
    }
    FILE* tabbed = fopen(tmp_obj, "w");
    assert(tabbed != NULL);
    assert(fputs("v\t0 0 0\nv 1 0 0\nv 0 1 0\nf 1 2 3\n", tabbed) != EOF);
    assert(fclose(tabbed) == 0);
    FacetMesh* tabbed_mesh = facet_obj_read(tmp_obj);
    assert(tabbed_mesh != NULL);
    assert(tabbed_mesh->vertex_count == 3 && tabbed_mesh->index_count == 3);
    facet_mesh_free(tabbed_mesh);
    // A valid first triangle must not silently truncate a polygon. The
    // triangle-only reader rejects an untriangulated face as a whole.
    FILE* quad = fopen(tmp_obj, "w");
    assert(quad != NULL);
    assert(fputs("v 0 0 0\nv 1 0 0\nv 1 1 0\nv 0 1 0\n"
                 "f 1 2 3 4\n", quad) != EOF);
    assert(fclose(quad) == 0);
    assert(facet_obj_read(tmp_obj) == NULL);

    facet_mesh_free(cyl);
    facet_mesh_free(read_stl);
    facet_mesh_free(read_obj);
    printf("  -> STL and OBJ IO Tests PASSED\n");
}
