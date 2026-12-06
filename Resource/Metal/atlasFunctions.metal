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

// Vertex shader for drawing font glyph quads. 'vertices' should be filled using Swift's QuadVertices2f for each glyph cell.
vertex RasterizerData atlasVertexShader(
    uint                        vertexID [[vertex_id]],
    constant Vertex2f*          vertices [[buffer(0)]],  // input buffer layout must match Vertex2f (position, textureCoordinate)
    constant Uniforms*          uniforms [[buffer(1)]]
)
{
    RasterizerData out;

    float4 position = float4(vertices[vertexID].position, 0.0f, 1.0f);
    out.position    = uniforms[vertexID].mvpMatrix * position;
    out.texCoord    = vertices[vertexID].textureCoordinate;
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

