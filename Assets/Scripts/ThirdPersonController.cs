using UnityEngine;

[RequireComponent(typeof(CharacterController))]
public class ThirdPersonController : MonoBehaviour
{
    [Header("Movement")]
    [SerializeField] private float walkSpeed = 4.5f;
    [SerializeField] private float runSpeed = 7.5f;
    [SerializeField] private float gravity = -22f;
    [SerializeField] private float turnSpeed = 12f;

    private CharacterController characterController;
    private Vector3 verticalVelocity;
    private Vector2 touchMove;
    private bool touchRunning;

    public void SetTouchMove(Vector2 value) => touchMove = Vector2.ClampMagnitude(value, 1f);
    public void SetTouchRunning(bool value) => touchRunning = value;

    private void Awake()
    {
        characterController = GetComponent<CharacterController>();
    }

    private void Update()
    {
        Vector2 input = new Vector2(Input.GetAxisRaw("Horizontal"), Input.GetAxisRaw("Vertical"));
        if (input.sqrMagnitude < 0.01f && touchMove.sqrMagnitude > 0.01f)
            input = touchMove;

        input = Vector2.ClampMagnitude(input, 1f);
        bool running = Input.GetKey(KeyCode.LeftShift) || Input.GetKey(KeyCode.RightShift) || touchRunning;
        float speed = running ? runSpeed : walkSpeed;

        Transform cameraTransform = Camera.main != null ? Camera.main.transform : transform;
        Vector3 forward = Vector3.ProjectOnPlane(cameraTransform.forward, Vector3.up).normalized;
        Vector3 right = Vector3.ProjectOnPlane(cameraTransform.right, Vector3.up).normalized;
        Vector3 move = (forward * input.y + right * input.x).normalized;

        if (move.sqrMagnitude > 0.001f)
        {
            Quaternion targetRotation = Quaternion.LookRotation(move, Vector3.up);
            transform.rotation = Quaternion.Slerp(transform.rotation, targetRotation, turnSpeed * Time.deltaTime);
        }

        if (characterController.isGrounded && verticalVelocity.y < 0f)
            verticalVelocity.y = -2f;

        verticalVelocity.y += gravity * Time.deltaTime;
        characterController.Move((move * speed + verticalVelocity) * Time.deltaTime);
    }
}
