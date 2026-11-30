import React, { Binding } from "@rbxts/react";
import { useTween } from "@rbxts/react-ripple";
import { IconElementProps, MirrorElementProps, ScalableElementProps } from "../../Interfaces/";
import { CleanThemeContext } from "../../Contexts/";
import { useDirection } from "../../Contexts/direction.context";
import { DefaultIconSet } from "../../Theme";

export interface IconProps extends IconElementProps, ScalableElementProps, MirrorElementProps, React.InstanceProps<ImageLabel> {
    color?: Color3;
    Size?: UDim2;
    spinning?: boolean;
    speed?: number;
    Rotation?: number | Binding<number>;
    name?: string;
}

function SpinningIcon(props: IconProps) {
    const [rotation, tween] = useTween(0, {
        duration: props.speed ?? 1,
        easing: "linear",
        repeats: math.huge,
    });

    React.useEffect(() => {
        tween.setGoal(360);
        tween.start()

    }, []);
    return <frame key={props.name ?? "Icon"} BackgroundTransparency={1} BorderSizePixel={0} Size={UDim2.fromOffset(0, 0)} AutomaticSize={Enum.AutomaticSize.XY} LayoutOrder={props.LayoutOrder}>
        <Icon Size={props.Size} color={props.color} icon={props.icon} scale={props.scale} Rotation={rotation} mirror={props.mirror} />
    </frame>
}

export function Icon(props: IconProps) {
    const theme = React.useContext(CleanThemeContext);
    const dir = useDirection(props.mirror);

    const iconName = props.icon === undefined ? undefined : dir.flipIcon(props.icon);
    const flipped = iconName !== props.icon;

    const iconId =
        iconName === undefined
            ? undefined
            : theme.icons[iconName] ?? DefaultIconSet[iconName];

    const rotation = !flipped || props.Rotation === undefined
        ? props.Rotation
        : typeIs(props.Rotation, "number")
            ? 0 - props.Rotation
            : props.Rotation.map((value) => 0 - value);

    const size = theme.iconSize[props.scale ?? theme.default.scale];
    if (props.spinning)
        return <SpinningIcon {...props} />

    return (
        <imagelabel
            key={props.name ?? "Icon"}
            AnchorPoint={props.AnchorPoint}
            Rotation={rotation}
            Size={props.Size ?? UDim2.fromOffset(size, size)}
            Position={props.Position}
            LayoutOrder={props.LayoutOrder}
            Image={
                iconId === undefined
                    ? undefined
                    : `rbxassetid://${iconId}`
            }
            BackgroundTransparency={props.BackgroundTransparency ?? 1}
            ImageColor3={props.color ?? theme.colors.intents.primary.default.textColor}

            ZIndex={props.ZIndex}
            Visible={props.Visible}
            Active={props.Active}
            Archivable={props.Archivable}
            BackgroundColor3={props.BackgroundColor3}
            BorderColor3={props.BorderColor3}
            BorderMode={props.BorderMode}
            BorderSizePixel={props.BorderSizePixel === undefined ? 0 : props.BorderSizePixel}
            ClipsDescendants={props.ClipsDescendants}
            Selectable={props.Selectable}
            SelectionImageObject={props.SelectionImageObject}
            SizeConstraint={props.SizeConstraint}
            Tag={props.Tag}
            AutoLocalize={props.AutoLocalize}
            RootLocalizationTable={props.RootLocalizationTable}
            NextSelectionDown={props.NextSelectionDown}
            NextSelectionLeft={props.NextSelectionLeft}
            NextSelectionRight={props.NextSelectionRight}
            NextSelectionUp={props.NextSelectionUp}
            SelectionGroup={props.SelectionGroup}
            SelectionOrder={props.SelectionOrder}

            ImageRectOffset={props.ImageRectOffset}
            ImageRectSize={props.ImageRectSize}
            ImageTransparency={props.ImageTransparency}
            ResampleMode={props.ResampleMode}
            ScaleType={props.ScaleType}
            SliceCenter={props.SliceCenter}
            SliceScale={props.SliceScale}
            TileSize={props.TileSize}

            Change={props.Change}
            Event={props.Event}
        />
    );
}