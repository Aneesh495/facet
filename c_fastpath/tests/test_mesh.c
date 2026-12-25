#include "facet_mesh.h"
#include "facet_primitives.h"
#include <stdio.h>
#include <assert.h>
#include <math.h>

static void test_surface_centroid_refinement(void) {
    FacetMesh* m = facet_mesh_create(8,12);
    assert(m != NULL);
    uint32_t a = facet_mesh_add_vertex(m, (FacetVec3){0,0,0});
    uint32_t b = facet_mesh_add_vertex(m, (FacetVec3){6,0,0});
    uint32_t c = facet_mesh_add_vertex(m, (FacetVec3){0,3,0});
    facet_mesh_add_triangle(m,a,b,c);
    double area = 0; FacetVec3 centroid;
    assert(facet_mesh_surface_centroid(m,&area,&centroid));
    assert(fabs(area-9)<1e-12 && fabs(centroid.x-2)<1e-12 && fabs(centroid.y-1)<1e-12);
    // Unequal triangles partition identical surface; unweighted face centers change.
    uint32_t d = facet_mesh_add_vertex(m,(FacetVec3){1,0,0});
    m->index_count=0;
    facet_mesh_add_triangle(m,a,d,c); facet_mesh_add_triangle(m,d,b,c);
    assert(facet_mesh_surface_centroid(m,&area,&centroid));
    assert(fabs(area-9)<1e-12 && fabs(centroid.x-2)<1e-12 && fabs(centroid.y-1)<1e-12);
    facet_mesh_add_triangle(m,a,a,a);
    assert(facet_mesh_surface_centroid(m,&area,&centroid));
    assert(fabs(area-9)<1e-12);
    facet_mesh_add_triangle(m,a,b,999);
    assert(!facet_mesh_surface_centroid(m,&area,&centroid));
    facet_mesh_free(m);
}


void run_test_mesh(void) {
    printf("[TEST] Running Mesh Topology and Euler Tests...\n");

    FacetMesh* cube = facet_primitive_cube(2.0, 2.0, 2.0);
    assert(cube != NULL);
    assert(cube->index_count == 36); // 12 triangles * 3

    int32_t chi = 0;
    bool is_manifold = facet_mesh_validate_manifold(cube, &chi);
    assert(is_manifold == true);
    assert(chi == 2);

    FacetAABB aabb = facet_mesh_compute_aabb(cube);
    assert(aabb.min_pt.x <= -1.0 && aabb.max_pt.x >= 1.0);
    assert(aabb.min_pt.y <= -1.0 && aabb.max_pt.y >= 1.0);
    assert(aabb.min_pt.z <= -1.0 && aabb.max_pt.z >= 1.0);

    facet_mesh_free(cube);
    test_surface_centroid_refinement();
    printf("  -> Mesh Topology and Euler Tests PASSED\n");
}
