//
//  atlasFunctions.metal
//  MultiGraphicsKit
//
//  Created by Tomoo Hamada on 2026/11/21.
//

/**
 * Metal shaders for font rendering using an atlas.
 * Expects vertex buffers built using Vertex2f and quad geometry generated via QuadVertices2f in Swift.
 * Each quad typically maps to a single glyph in the font atlas.
 */

#include <metal_stdlib>
#include "MultiGraphicsKit/MIGraphicsType.h"

using namespace metal;

// Output structure from vertex stage. texCoord is the location within the font atlas.
struct RasterizerData
{
    float4 position [[position]];
    float2 texCoord; // corresponds to a cell in the font atlas
};

vertex RasterizerData atlasVertexShader(
    uint                vertexID [[vertex_id]],
    constant Vertex2f*  vertices [[buffer(0)]],
    constant Uniforms&  uniforms [[buffer(1)]]
)
{
    RasterizerData out;

    float2 pixelPos = vertices[vertexID].position;
    float2 viewport = float2(uniforms.viewportSize);
    float2 ndc;

    ndc.x = (pixelPos.x / viewport.x) * 2.0 - 1.0;
    ndc.y = 1.0 - (pixelPos.y / viewport.y) * 2.0;

    out.position = float4(ndc, 0.0, 1.0);
    out.texCoord = vertices[vertexID].textureCoordinate;

    return out;
}

// Fragment shader for sampling a glyph from the font atlas texture.
fragment float4 atlasFragmentShader(
    RasterizerData in [[stage_in]],
    texture2d<float> atlasTexture [[texture(0)]] // font atlas texture, typically one glyph per cell
)
{
    constexpr sampler s(
        min_filter::linear,
        mag_filter::linear
    );

    // sampled color corresponds to one glyph pixel from the font atlas
    float4 color =
        atlasTexture.sample(
            s,
            in.texCoord);

    return color;
}

