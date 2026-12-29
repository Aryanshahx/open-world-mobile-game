using UnityEngine;

[RequireComponent(typeof(CharacterController))]
public class ThirdPersonController : MonoBehaviour
{
    [Header("Movement")]
    [SerializeField] private float walkSpeed=4.5f;
    [SerializeField] private float runSpeed=7.5f;
    [SerializeField] private float gravity=-22f;
    [SerializeField] private float turnSpeed=12f;
    [Header("Touch")]
    [SerializeField] private float touchSensitivity=0.012f;

    private CharacterController characterController;
    private Vector3 verticalVelocity;
    private Vector2 touchMove;
    private int moveFingerId=-1;
    private Vector2 moveStart;

    private void Awake() { characterController=GetComponent<CharacterController>(); }

    private void Update()
    {
        ReadMovementTouch();
        Vector2 input=new Vector2(Input.GetAxisRaw("Horizontal"),Input.GetAxisRaw("Vertical"));
        if(Application.isMobilePlatform || input.sqrMagnitude<0.01f)
            if(touchMove.sqrMagnitude>0.001f) input=touchMove;

        input=Vector2.ClampMagnitude(input,1f);
        bool running=Input.GetKey(KeyCode.LeftShift)||Input.GetKey(KeyCode.RightShift);
        float speed=running?runSpeed:walkSpeed;
        Transform cam=Camera.main!=null?Camera.main.transform:transform;
        Vector3 forward=Vector3.ProjectOnPlane(cam.forward,Vector3.up).normalized;
        Vector3 right=Vector3.ProjectOnPlane(cam.right,Vector3.up).normalized;
        Vector3 move=forward*input.y+right*input.x;
        if(move.sqrMagnitude>1f) move.Normalize();

        if(move.sqrMagnitude>0.001f)
        {
            Quaternion desired=Quaternion.LookRotation(move,Vector3.up);
            transform.rotation=Quaternion.Slerp(transform.rotation,desired,turnSpeed*Time.deltaTime);
        }
        if(characterController.isGrounded && verticalVelocity.y<0f) verticalVelocity.y=-2f;
        verticalVelocity.y+=gravity*Time.deltaTime;
        characterController.Move((move*speed+verticalVelocity)*Time.deltaTime);
    }

    private void ReadMovementTouch()
    {
        bool found=false;
        for(int i=0;i<Input.touchCount;i++)
        {
            Touch touch=Input.GetTouch(i);
            if(touch.position.x>Screen.width*0.52f) continue;
            if(touch.phase==TouchPhase.Began && moveFingerId==-1)
            {
                moveFingerId=touch.fingerId;
                moveStart=touch.position;
                touchMove=Vector2.zero;
                found=true;
                break;
            }
            if(touch.fingerId==moveFingerId)
            {
                found=true;
                if(touch.phase==TouchPhase.Moved || touch.phase==TouchPhase.Stationary)
                    touchMove=Vector2.ClampMagnitude((touch.position-moveStart)*touchSensitivity,1f);
                if(touch.phase==TouchPhase.Ended || touch.phase==TouchPhase.Canceled)
                {
                    moveFingerId=-1;
                    touchMove=Vector2.zero;
                }
                break;
            }
        }
        if(!found && moveFingerId!=-1 && Input.touchCount==0)
        {
            moveFingerId=-1;
            touchMove=Vector2.zero;
        }
    }
}
