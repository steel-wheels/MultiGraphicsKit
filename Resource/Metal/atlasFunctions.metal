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
        float4 foregroundColor;
        float4 backgroundColor;
};

vertex RasterizerData atlasVertexShader(
        uint                        vertexID  [[vertex_id]],
        constant MGVertex2f *       vertices  [[buffer(0)]],
        constant MGViewPoint2D &    viewpoint [[buffer(1)]],
        constant MGFontColor *      colors    [[buffer(2)]]
)
{
        RasterizerData out;

        float2 pixelPos = vertices[vertexID].position;
        float2 viewport = float2(viewpoint.viewportSize);
        float2 ndc;
        ndc.x = (pixelPos.x / viewport.x) * 2.0 - 1.0;
        ndc.y = 1.0 - (pixelPos.y / viewport.y) * 2.0;
        out.position = float4(ndc, 0.0, 1.0);
        out.texCoord = vertices[vertexID].textureCoordinate;

        // one character has 6 vertices
        uint characterIndex = vertexID / 6;
        out.foregroundColor = colors[characterIndex].foregroundColor;
        out.backgroundColor = colors[characterIndex].backgroundColor;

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

        float4 color = atlasTexture.sample(
            s,
            in.texCoord);

        float alpha = color.a;

        float4 result = mix(
            in.backgroundColor,
            in.foregroundColor,
            alpha
        );

        return result ;
}

