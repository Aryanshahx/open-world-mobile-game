using UnityEngine;

public static class RuntimeBootstrap
{
    [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
    private static void CreatePrototype()
    {
        if (Object.FindObjectOfType<PrototypeWorld>() != null) return;
        new GameObject("Prototype World").AddComponent<PrototypeWorld>();
    }
}

public class PrototypeWorld : MonoBehaviour
{
    private void Start()
    {
        CreateLighting();
        CreateGroundAndRoads();
        CreateBuildings();
        CreatePlayer();
        CreateInstructions();
    }

    private void CreateLighting()
    {
        RenderSettings.ambientLight = new Color(0.62f, 0.66f, 0.72f);
        var lightObject = new GameObject("Sun");
        var light = lightObject.AddComponent<Light>();
        light.type = LightType.Directional;
        light.intensity = 1.15f;
        lightObject.transform.rotation = Quaternion.Euler(50f, -30f, 0f);
    }

    private void CreateGroundAndRoads()
    {
        CreatePrimitive(PrimitiveType.Plane, "City Ground", new Vector3(0, -0.1f, 0), new Vector3(12, 1, 12), new Color(0.24f, 0.42f, 0.25f));
        CreatePrimitive(PrimitiveType.Cube, "Main Road", new Vector3(0, 0.01f, 0), new Vector3(12, 0.08f, 3.2f), new Color(0.15f, 0.16f, 0.18f));
        CreatePrimitive(PrimitiveType.Cube, "Cross Road", new Vector3(0, 0.02f, 0), new Vector3(3.2f, 0.09f, 12), new Color(0.15f, 0.16f, 0.18f));
        for (int i = -5; i <= 5; i++)
        {
            if (i == 0) continue;
            CreatePrimitive(PrimitiveType.Cube, "Road Marking", new Vector3(i, 0.07f, 0), new Vector3(0.42f, 0.015f, 0.07f), new Color(0.95f, 0.85f, 0.35f));
            CreatePrimitive(PrimitiveType.Cube, "Road Marking", new Vector3(0, 0.07f, i), new Vector3(0.07f, 0.015f, 0.42f), new Color(0.95f, 0.85f, 0.35f));
        }
    }

    private void CreateBuildings()
    {
        Vector3[] positions = {
            new Vector3(-4.5f, 0, -4.5f), new Vector3(4.5f, 0, -4.5f),
            new Vector3(-4.5f, 0, 4.5f), new Vector3(4.5f, 0, 4.5f),
            new Vector3(-8f, 0, 0), new Vector3(8f, 0, 0),
            new Vector3(0, 0, -8f), new Vector3(0, 0, 8f)
        };
        Color[] colors = {
            new Color(0.68f,0.67f,0.62f), new Color(0.48f,0.55f,0.64f),
            new Color(0.72f,0.58f,0.46f), new Color(0.55f,0.62f,0.52f)
        };
        for (int i = 0; i < positions.Length; i++)
        {
            float height = 2.5f + (i % 3) * 1.4f;
            CreatePrimitive(PrimitiveType.Cube, "City Building " + (i + 1),
                positions[i] + Vector3.up * (height * 0.5f),
                new Vector3(2.2f, height, 2.2f), colors[i % colors.Length]);
        }
    }

    private void CreatePlayer()
    {
        GameObject player = CreatePrimitive(PrimitiveType.Capsule, "Player", new Vector3(0, 1.1f, -2f), Vector3.one, new Color(0.12f, 0.38f, 0.85f));
        player.GetComponent<Collider>().enabled = false;
        CharacterController controller = player.AddComponent<CharacterController>();
        controller.height = 1.8f;
        controller.radius = 0.38f;
        controller.center = new Vector3(0, 0, 0);
        player.AddComponent<ThirdPersonController>();

        GameObject cameraObject = new GameObject("Main Camera");
        cameraObject.tag = "MainCamera";
        Camera camera = cameraObject.AddComponent<Camera>();
        camera.fieldOfView = 65f;
        cameraObject.AddComponent<AudioListener>();
        FollowCamera follow = cameraObject.AddComponent<FollowCamera>();
        follow.SetTarget(player.transform);
    }

    private void CreateInstructions()
    {
        new GameObject("Prototype HUD").AddComponent<PrototypeHUD>();
    }

    private GameObject CreatePrimitive(PrimitiveType type, string objectName, Vector3 position, Vector3 scale, Color color)
    {
        GameObject item = GameObject.CreatePrimitive(type);
        item.name = objectName;
        item.transform.position = position;
        item.transform.localScale = scale;
        Renderer renderer = item.GetComponent<Renderer>();
        if (renderer != null)
        {
            renderer.material = new Material(Shader.Find("Universal Render Pipeline/Lit") ?? Shader.Find("Standard"));
            renderer.material.color = color;
        }
        return item;
    }
}

public class PrototypeHUD : MonoBehaviour
{
    private GUIStyle style;
    private void OnGUI()
    {
        if (style == null)
        {
            style = new GUIStyle(GUI.skin.label);
            style.fontSize = Mathf.Max(14, Screen.height / 42);
            style.normal.textColor = Color.white;
        }
        GUI.Box(new Rect(12, 12, Mathf.Min(390, Screen.width - 24), 76), "");
        GUI.Label(new Rect(24, 20, 360, 28), "OPEN WORLD PROTOTYPE  |  TEST BUILD", style);
        GUI.Label(new Rect(24, 48, 360, 28), Application.isMobilePlatform
            ? "Left side: move   •   Right side: look"
            : "WASD: move   •   Shift: run   •   Right mouse: look", style);
    }
}
