//
//  atlasFunctions.metal
//  MultiGraphicsKit
//
//  Created by Tomoo Hamada on 2026/11/21.
//

#include <metal_stdlib>
#include "MultiGraphicsKit/MIGraphicsType.h"

using namespace metal;

struct RasterizerData
{
    float4 position [[position]];
    float2 texCoord;
};

vertex RasterizerData atlasVertexShader(
    uint                        vertexID [[vertex_id]],
    constant Vertex2f*          vertices [[buffer(0)]],
    constant Uniforms&          uniforms [[buffer(1)]]
)
{
    RasterizerData out;

    float4 position = float4(vertices[vertexID].position, 0.0f, 1.0f);
    out.position    = uniforms.mvpMatrix * position;
    out.texCoord    = vertices[vertexID].textureCoordinate;
    return out;
}

fragment float4 atlasFragmentShader(
    RasterizerData in [[stage_in]],
    texture2d<float> atlasTexture [[texture(0)]]
)
{
    constexpr sampler s(
        min_filter::linear,
        mag_filter::linear
    );

    float4 color =
        atlasTexture.sample(
            s,
            in.texCoord);

    return color;
}

