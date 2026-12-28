# Extend the right panel using its own side rails and bottom corners.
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
Includes = { "buttonstate.fxh" }
VertexStruct VS_OUTPUT {
    float4 vPosition : PDX_POSITION;
    float2 vTexCoord : TEXCOORD0;
};
VertexShader = {
    MainCode Panel
    [[
        VS_OUTPUT main(const VS_INPUT v)
        {
            VS_OUTPUT o;
            o.vTexCoord = v.vTexCoord;
            o.vPosition = mul(WorldViewProjectionMatrix, float4(v.vPosition.xy + float2(0,491)*v.vTexCoord.y,v.vPosition.z,1));
            return o;
        }
    ]]
}
PixelShader = {
    MainCode Status
    [[
        float4 main(const VS_OUTPUT v) : PDX_COLOR
        {
            float2 p = floor(v.vTexCoord * float2(272,110)) + 0.5;
            float row = p.y < 4.0 ? 48.0+p.y : (p.y < 85.0 ? 305.0+p.y : 491.0+p.y);
            row = p.y < 4.0 && (p.x<19.0 || p.x>253.0) ? 320.0 : row;
            return tex2D(MapTexture,float2(p.x,row)/float2(272,601))*Color;
        }
    ]]
}
BlendState BlendState {
    SourceBlend = "src_alpha"
    BlendEnable = yes
    DestBlend = "inv_src_alpha"
}
Effect Up { VertexShader = "Panel" PixelShader = "Status" }
Effect Down { VertexShader = "Panel" PixelShader = "Status" }
Effect Over { VertexShader = "Panel" PixelShader = "Status" }
Effect Disable { VertexShader = "Panel" PixelShader = "Status" }
Effect GreyedDown { VertexShader = "Panel" PixelShader = "Status" }
Effect GreyedUp { VertexShader = "Panel" PixelShader = "Status" }
Effect GreyedOver { VertexShader = "Panel" PixelShader = "Status" }
