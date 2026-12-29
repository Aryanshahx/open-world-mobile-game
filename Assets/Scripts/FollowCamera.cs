using UnityEngine;

public class FollowCamera : MonoBehaviour
{
    [SerializeField] private Transform target;
    [SerializeField] private float distance = 6.5f;
    [SerializeField] private float height = 2.8f;
    [SerializeField] private float sensitivity = 0.18f;
    [SerializeField] private float smooth = 12f;

    private float yaw;
    private float pitch = 12f;
    private Vector2 lastPointer;
    private int activeTouchId = -1;

    public void SetTarget(Transform value) => target = value;

    private void LateUpdate()
    {
        if (target == null) return;

        if (Input.GetMouseButton(1))
        {
            yaw += Input.GetAxis("Mouse X") * 3f;
            pitch -= Input.GetAxis("Mouse Y") * 2f;
        }

        for (int i = 0; i < Input.touchCount; i++)
        {
            Touch touch = Input.GetTouch(i);
            if (touch.position.x < Screen.width * 0.5f) continue;

            if (touch.phase == TouchPhase.Began && activeTouchId == -1)
            {
                activeTouchId = touch.fingerId;
                lastPointer = touch.position;
            }
            else if (touch.fingerId == activeTouchId)
            {
                if (touch.phase == TouchPhase.Moved)
                {
                    Vector2 delta = touch.position - lastPointer;
                    yaw += delta.x * sensitivity;
                    pitch -= delta.y * sensitivity;
                    lastPointer = touch.position;
                }
                if (touch.phase == TouchPhase.Ended || touch.phase == TouchPhase.Canceled)
                    activeTouchId = -1;
            }
        }

        pitch = Mathf.Clamp(pitch, -5f, 55f);
        Quaternion rotation = Quaternion.Euler(pitch, yaw, 0f);
        Vector3 focus = target.position + Vector3.up * height;
        Vector3 desired = focus - rotation * Vector3.forward * distance;
        transform.position = Vector3.Lerp(transform.position, desired, smooth * Time.deltaTime);
        transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(focus - transform.position), smooth * Time.deltaTime);
    }
}
