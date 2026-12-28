# Frames from left to right: idle, hover and pressed.
# The picture and live region name draw above this button. The transparent
# nameplate and clasps let their colours follow the engine's button state.
PixelShader = {
    Samplers = {
        MapTexture = {
            Index = 0
            AddressU = "Clamp"
            AddressV = "Clamp"
            MagFilter = "Point"
            MinFilter = "Point"
            MipFilter = "None"
        }
    }
}
VertexStruct VS_INPUT {
    float3 vPosition : POSITION;
    float2 vTexCoord : TEXCOORD0;
};
VertexStruct VS_OUTPUT {
    float4 vPosition : PDX_POSITION;
    float2 vTexCoord : TEXCOORD0;
};
ConstantBuffer( 0, 0 ) {
    float4x4 WorldViewProjectionMatrix;
    float4 Color;
    float2 Offset;
    float2 NextOffset;
    float Time;
    float AnimationTime;
}
VertexShader = {
    MainCode Frame
    [[
        VS_OUTPUT main(const VS_INPUT v)
        {
            VS_OUTPUT o;
            o.vPosition = mul(WorldViewProjectionMatrix, float4(v.vPosition, 1.0));
            o.vTexCoord = v.vTexCoord;
            return o;
        }
    ]]
}
PixelShader = {
    MainCode Rest
    [[
        float4 main(const VS_OUTPUT v) : PDX_COLOR
        {
            float chosen = step(0.16, Offset.x);
            return tex2D(MapTexture, v.vTexCoord + float2(chosen * (2.0 / 3.0), 0.0)) * Color;
        }
    ]]
    MainCode Hover
    [[
        float4 main(const VS_OUTPUT v) : PDX_COLOR
        {
            float x = (1.0 + step(0.16, Offset.x)) / 3.0;
            return tex2D(MapTexture, v.vTexCoord + float2(x, 0.0)) * Color;
        }
    ]]
    MainCode Press
    [[
        float4 main(const VS_OUTPUT v) : PDX_COLOR
        {
            return tex2D(MapTexture, v.vTexCoord + float2(2.0 / 3.0, 0.0)) * Color;
        }
    ]]
}
BlendState BlendState {
    SourceBlend = "src_alpha"
    DestBlend = "inv_src_alpha"
    BlendEnable = yes
    AlphaTest = no
}
Effect Up         { VertexShader = "Frame" PixelShader = "Rest" }
Effect Over       { VertexShader = "Frame" PixelShader = "Hover" }
Effect Down       { VertexShader = "Frame" PixelShader = "Press" }
Effect Disable    { VertexShader = "Frame" PixelShader = "Press" }
Effect GreyedUp   { VertexShader = "Frame" PixelShader = "Rest" }
Effect GreyedOver { VertexShader = "Frame" PixelShader = "Hover" }
Effect GreyedDown { VertexShader = "Frame" PixelShader = "Press" }
