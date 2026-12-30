#include "facet_math.h"
#include <stdio.h>
#include <assert.h>
#include <math.h>
#include <float.h>

void run_test_math(void) {
    printf("[TEST] Running Vector and Determinant Math Tests...\n");

    FacetVec3 v1 = facet_vec3_create(1.0, 2.0, 3.0);
    FacetVec3 v2 = facet_vec3_create(4.0, 5.0, 6.0);

    FacetVec3 v_add = facet_vec3_add(v1, v2);
    assert(fabs(v_add.x - 5.0) < 1e-9);
    assert(fabs(v_add.y - 7.0) < 1e-9);
    assert(fabs(v_add.z - 9.0) < 1e-9);

    double dot = facet_vec3_dot(v1, v2);
    assert(fabs(dot - 32.0) < 1e-9);

    FacetVec3 cross = facet_vec3_cross(v1, v2);
    // (1,2,3) x (4,5,6) = (-3, 6, -3)
    assert(fabs(cross.x - (-3.0)) < 1e-9);
    assert(fabs(cross.y - 6.0) < 1e-9);
    assert(fabs(cross.z - (-3.0)) < 1e-9);

    // Orientation determinant of standard unit tetrahedron
    FacetVec3 a = facet_vec3_create(0, 0, 0);
    FacetVec3 b = facet_vec3_create(1, 0, 0);
    FacetVec3 c = facet_vec3_create(0, 1, 0);
    FacetVec3 d = facet_vec3_create(0, 0, 1);

    double orient = facet_orient3d(a, b, c, d);
    assert(orient > 0.0);

    // Norms must not square finite components into overflow or underflow.
    FacetVec3 huge = facet_vec3_create(3e200, 4e200, 0);
    assert(isfinite(facet_vec3_norm(huge)));
    assert(fabs(facet_vec3_norm(huge) / 5e200 - 1.0) < 1e-14);
    FacetVec3 tiny = facet_vec3_create(3e-200, 4e-200, 0);
    assert(fabs(facet_vec3_norm(tiny) / 5e-200 - 1.0) < 1e-14);

    // A direction can be normalized even if its true length exceeds DBL_MAX.
    FacetVec3 extreme = facet_vec3_normalize(facet_vec3_create(DBL_MAX, DBL_MAX, 0));
    assert(isfinite(extreme.x) && isfinite(extreme.y));
    assert(fabs(extreme.x - sqrt(0.5)) < 1e-14);
    assert(fabs(extreme.y - sqrt(0.5)) < 1e-14);
    assert(fabs(facet_vec3_norm(extreme) - 1.0) < 1e-14);
    FacetVec3 regular = facet_vec3_normalize(facet_vec3_create(-3, 4, 0));
    assert(fabs(regular.x + 0.6) < 1e-14 && fabs(regular.y - 0.8) < 1e-14);
    // Preserve the existing near-zero normalization convention.
    FacetVec3 small = facet_vec3_create(1e-13, 0, 0);
    FacetVec3 unchanged = facet_vec3_normalize(small);
    assert(unchanged.x == small.x && unchanged.y == 0 && unchanged.z == 0);

    // Exact 3-4-5 directions throughout the exponent range, independent
    // of the implementation's norm formula.
    for (int exponent = -300; exponent <= 300; exponent += 25) {
        double scale = pow(10.0, exponent);
        FacetVec3 sample = facet_vec3_create(-3.0 * scale, 0, 4.0 * scale);
        assert(fabs(facet_vec3_norm(sample) / (5.0 * scale) - 1.0) < 1e-13);
        FacetVec3 direction = facet_vec3_normalize(sample);
        if (5.0 * scale > 1e-12) {
            assert(fabs(direction.x + 0.6) < 1e-13 && fabs(direction.z - 0.8) < 1e-13);
        } else {
            assert(direction.x == sample.x && direction.z == sample.z);
        }
    }
    printf("  -> Vector and Determinant Tests PASSED\n");
}
