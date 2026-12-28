## Includes

Includes = {

}


## Samplers

PixelShader =
{
	Samplers =
	{
		SimpleTexture =
		{
			AddressV = "Wrap"
			MagFilter = "Linear"
			AddressU = "Wrap"
			Index = 0
			MipFilter = "Linear"
			MinFilter = "Point"
		}


	}
}


## Vertex Structs

VertexStruct VS_INPUT
{
    float4 vPosition  	: POSITION;
    float2 vTexCoord  	: TEXCOORD0;
	float4 vFillColor 	: PDX_COLOR;
	float4 vBorderColor : TEXCOORD1;
};


VertexStruct VS_OUTPUT
{
    float4  vPosition 	: PDX_POSITION;
    float2  vTexCoord 	: TEXCOORD0;
	float4 vFillColor 	: PDX_COLOR;
	float4 vBorderColor : TEXCOORD1;
};


VertexStruct VS_FLAG_INPUT
{
    float4 vPosition  	: POSITION;
    float2 vTexCoord  	: TEXCOORD0;
	float4 vFillColor 	: PDX_COLOR;
	float4 vBorderColor : TEXCOORD1;
    float2 vTexCoordFlag : TEXCOORD2;
};


VertexStruct VS_FLAG_OUTPUT
{
    float4  vPosition 	: PDX_POSITION;
    float2  vTexCoord 	: TEXCOORD0;
	float4 vFillColor 	: PDX_COLOR;
	float4 vBorderColor : TEXCOORD1;
    float2 vTexCoordFlag : TEXCOORD2;
};


## Constant Buffers

ConstantBuffer( 0, 0 )
{
	float4x4 	Matrix;//			: register( c0 );
	float4		ModColor;
}

ConstantBuffer( 1, 16 )
{
	float4		CustomColor0;
	float4		CustomColor1;
	float4		CustomColor2;
	float4		CustomColor3;
	float		FieldCutoff;
}

## Shared Code

## Vertex Shaders

VertexShader =
{
	MainCode VertexShaderText3D
	[[
		VS_OUTPUT main(const VS_INPUT v )
		{
		    VS_OUTPUT Out;
		    Out.vPosition  	= mul( Matrix, v.vPosition );

		    Out.vTexCoord  	= v.vTexCoord;

			Out.vFillColor	= v.vFillColor * ModColor;
			Out.vBorderColor = float4( ( v.vBorderColor * ModColor ).rgb, v.vBorderColor.a );

		    return Out;
		}
	]]

	MainCode VertexShaderText
	[[
		VS_OUTPUT main(const VS_INPUT v )
		{
		    VS_OUTPUT Out;
		    Out.vPosition  	= mul( Matrix, v.vPosition );

		    Out.vTexCoord  	= v.vTexCoord;

			Out.vFillColor	= v.vFillColor * ModColor;
			Out.vBorderColor = float4( ( v.vBorderColor * ModColor ).rgb, v.vBorderColor.a );

		    // EDG recommended_nations: the lobby adds DLC status after every title. Its trailing
            // parenthesis uses color q. The 7px spacer in the recommended_nations title puts
            // only this one at x=225 in EDG's 14px tooltip font.
            float3 colorDelta = abs(v.vFillColor.rgb - float3(253.0,252.0,254.0)/255.0);
            if (colorDelta.r < 0.002 && colorDelta.g < 0.002 && colorDelta.b < 0.002)
            {
                Out.vFillColor.rgb = ModColor.rgb;
                float2 corner = step(float2(0.0166,0.037), v.vTexCoord);
                if (abs(v.vPosition.x - (225.0 + 5.0 * corner.x)) < 0.7 &&
                    abs(v.vTexCoord.x - (0.01172 + 0.00977 * corner.x)) < 0.002 &&
                    abs(v.vTexCoord.y - (0.03027 + 0.01367 * corner.y)) < 0.002)
                {
                    float2 shift = float2(lerp(-103.0,2.0,corner.x),lerp(2.0,-2.0,corner.y));
                    Out.vPosition = mul(Matrix, v.vPosition + float4(shift,0.0,0.0));
                    Out.vTexCoord = float2(-2.0,-2.0);
                }
            }
            return Out;
		}
	]]

	MainCode VertexShaderFlagText
	[[
		VS_FLAG_OUTPUT main(const VS_FLAG_INPUT v )
		{
		    VS_FLAG_OUTPUT Out;
		    Out.vPosition  	= mul( Matrix, v.vPosition );

		    Out.vTexCoord  	= v.vTexCoord;
			Out.vTexCoordFlag  	= v.vTexCoordFlag;

			Out.vFillColor	= v.vFillColor * ModColor;
			Out.vBorderColor = float4( ( v.vBorderColor * ModColor ).rgb, v.vBorderColor.a );

		    return Out;
		}
	]]

}


## Pixel Shaders

PixelShader =
{
	MainCode PixelShaderText
	[[
		float4 main( VS_OUTPUT v ) : PDX_COLOR
		{
		    float4 TexColor = tex2D( SimpleTexture, v.vTexCoord );

			float4 OutColor = TexColor * v.vFillColor;

			//TODO: Replace branching if performance is low or if just have time over.
			if( TexColor.a < v.vBorderColor.a * 0.75 )
			{
				OutColor = float4( v.vBorderColor.rgb, v.vFillColor.a ) * TexColor;
			}
			else if( TexColor.a < v.vBorderColor.a )
			{
				float3 MixColor = lerp( v.vBorderColor.rgb, v.vFillColor.rgb,  TexColor.a );
				OutColor = float4( MixColor, v.vFillColor.a ) * TexColor;
			}

		    // Only the EDG recommended_nations status cover uses this sentinel.
            if (v.vTexCoord.x < -1.5) return float4(0.071,0.067,0.067,v.vFillColor.a);
            return OutColor;
		}
	]]

	MainCode PixelShaderFlagText
	[[
		float4 main( VS_FLAG_OUTPUT v ) : PDX_COLOR
		{
			//return float4(1,1,1,1);

			float4 TexColor = tex2D( SimpleTexture, v.vTexCoord );

			if( v.vTexCoordFlag.x > FieldCutoff )
				TexColor = CustomColor3;

			float4 OutColor = TexColor * v.vFillColor;

			//TODO: Replace branching if performance is low or if just have time over.
			if( TexColor.a < v.vBorderColor.a * 0.75 )
			{
				OutColor = float4( v.vBorderColor.rgb, v.vFillColor.a ) * TexColor;
			}
			else if( TexColor.a < v.vBorderColor.a )
			{
				float3 MixColor = lerp( v.vBorderColor.rgb, v.vFillColor.rgb,  TexColor.a );
				OutColor = float4( MixColor, v.vFillColor.a ) * TexColor;
			}

		    return OutColor;
		}
	]]

	MainCode PixelShaderFlagTextColor
	[[
		float4 main( VS_FLAG_OUTPUT v ) : PDX_COLOR
		{
			float4 OutColor = tex2D( SimpleTexture, v.vTexCoord );
			OutColor = OutColor.r * CustomColor0 + OutColor.g * CustomColor1 + OutColor.b * CustomColor2;
			return OutColor;
		}
	]]

	MainCode PixelShaderFlagTextColorColony
	[[
		float4 main( VS_FLAG_OUTPUT v ) : PDX_COLOR
		{
			if( v.vTexCoordFlag.x > 0.5  )
				return CustomColor3 * v.vFillColor;;

			float4 OutColor = tex2D( SimpleTexture, v.vTexCoord );
			OutColor = OutColor.r * CustomColor0 + OutColor.g * CustomColor1 + OutColor.b * CustomColor2;

			return OutColor;
		}
	]]

}


## Blend States

BlendState BlendState
{
	SourceBlend = "SRC_ALPHA"
	AlphaTest = no
	BlendEnable = yes
	DestBlend = "INV_SRC_ALPHA"
}

## Rasterizer States

## Depth Stencil States

## Effects

Effect Text3D
{
	VertexShader = "VertexShaderText3D"
	PixelShader = "PixelShaderText"
}

Effect Text
{
	VertexShader = "VertexShaderText"
	PixelShader = "PixelShaderText"
}

Effect FlagTextColor
{
	VertexShader = "VertexShaderFlagText"
	PixelShader = "PixelShaderFlagTextColor"
}

Effect FlagText
{
	VertexShader = "VertexShaderFlagText"
	PixelShader = "PixelShaderFlagText"
}

Effect FlagTextColorColony
{
	VertexShader = "VertexShaderFlagText"
	PixelShader = "PixelShaderFlagTextColorColony"
}
