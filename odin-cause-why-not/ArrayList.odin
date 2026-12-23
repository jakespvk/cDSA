package main

import "core:mem"

ArrayList :: struct {
	len, capacity: u64,
	items:         []u8,
}

arrayList_Init :: proc(initial_capacity: u64) -> ^ArrayList {
	array_list_len_mem, err := mem.alloc(size = size_of(u64), allocator = context.allocator)

	if err != nil {
		panic("alloc error")
	}

	arrayList: ArrayList = auto_cast arrayListMem

	return cast(rawptr)arrayList
}

arrayList_Add :: proc(list: ^ArrayList, item: u8) {
	list.items[list.len] = item
}
