/*
 * @file MIGraphicsType.h
 * @description Define graphis type to share with metal
 * @par Copyright
 *   Copyright (C) 2026 Steel Wheels Project
 * @reference https://developer.apple.com/documentation/metal/creating-and-sampling-textures
 *
 */

#ifndef MIGraphicsType_h
#define MIGraphicsType_h

# include <simd/simd.h>

// Texture index values shared between shader and C code to ensure Metal shader buffer inputs match
//   Metal API texture set calls
typedef enum MGTextureIndex
{
    MGTextureIndexBaseColor = 0,
} MGTextureIndex;

//  This structure defines the layout of each vertex in the array of vertices set as an input to the
//    Metal vertex shader.  Since this header is shared between the .metal shader and C code,
//    you can be sure that the layout of the vertex array in the code matches the layout that
//    the vertex shader expects

typedef struct
{
    // Positions in pixel space. A value of 100 indicates 100 pixels from the origin/center.
    vector_float2 position;

    // 2D texture coordinate
    vector_float2 textureCoordinate;
} MGVertex2f ;

typedef struct {
    vector_uint2 viewportSize;
} MGViewPoint2D ;

typedef struct {
    vector_float4       rgba;
} MGColor;

typedef struct {
    vector_float4       foregroundColor;
    vector_float4       backgroundColor;
} MGFontColor;

#endif /* MIGraphicsType_h */
