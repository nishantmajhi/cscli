// Course: CSC479 Game Technology
// Lab (Unity) - object pooling instead of Instantiate/Destroy
// Creating and destroying many bullets or particles causes garbage collection
// spikes. A pool creates objects once, deactivates them when "destroyed" and
// reuses them. Unity 2021+ also ships UnityEngine.Pool.ObjectPool<T> (shown at the end).
// Unity: save as SimplePool.cs on an empty object; assign a prefab; call Get() and Release(obj).
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using System.Collections.Generic;
using UnityEngine;

public class SimplePool : MonoBehaviour
{
    [SerializeField] private GameObject prefab;
    [SerializeField] private int initialSize = 20;

    private readonly Queue<GameObject> available = new Queue<GameObject>();

    void Awake()
    {
        for (int i = 0; i < initialSize; i++) available.Enqueue(CreateInactive());
    }

    private GameObject CreateInactive()
    {
        GameObject obj = Instantiate(prefab, transform);    // parent under the pool: tidy Hierarchy
        obj.SetActive(false);
        return obj;
    }

    public GameObject Get(Vector3 position, Quaternion rotation)
    {
        GameObject obj = available.Count > 0 ? available.Dequeue() : CreateInactive();   // grow if empty
        obj.transform.SetPositionAndRotation(position, rotation);
        obj.SetActive(true);                                 // OnEnable runs: reset state there
        return obj;
    }

    public void Release(GameObject obj)
    {
        obj.SetActive(false);                                // instead of Destroy(obj)
        available.Enqueue(obj);
    }

    public int AvailableCount => available.Count;
}

/* Built-in pool (Unity 2021+):
   using UnityEngine.Pool;
   ObjectPool<GameObject> pool = new ObjectPool<GameObject>(
       createFunc: () => Instantiate(prefab),
       actionOnGet: o => o.SetActive(true),
       actionOnRelease: o => o.SetActive(false),
       actionOnDestroy: o => Destroy(o),
       defaultCapacity: 20, maxSize: 100);
   GameObject b = pool.Get();  ...  pool.Release(b);
*/
