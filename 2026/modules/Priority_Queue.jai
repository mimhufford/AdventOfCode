Priority_Queue :: struct (T: Type) {
    queue : [..]T;
    priority_function : (a: T, b: T) -> bool;
}

extract :: (using pq: *Priority_Queue) -> pq.T {
    value := queue[0];
    array_unordered_remove_by_index(*queue, 0);
    heapify(pq, 0);
    return value;
}

insert :: (using pq: *Priority_Queue, item: pq.T) {
    array_add(*queue, item);

    i := queue.count - 1;
    while i > 0 {
        parent := (i - 1) / 2;
        if !priority_function(queue[i], queue[parent]) break;
        swap(*queue[i], *queue[parent]);
        i = parent;
    }
}

is_empty :: (using pq: *Priority_Queue) -> bool { return queue.count == 0; }

#scope_file

heapify :: (using pq: *Priority_Queue, i: s64) {
    best := i; 

    l := 2 * i + 1; 
    if l < queue.count && priority_function(queue[l], queue[best]) best = l;

    r := 2 * i + 2; 
    if r < queue.count && priority_function(queue[r], queue[best]) best = r;

    if best == i return;

    swap(*queue[i], *queue[best]);
    heapify(pq, best);
}

#import "Basic";