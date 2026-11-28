fn main(score: u64, threshold: pub u64, receiver: pub Field) {
    assert(score > threshold);
}

#[test]
fn test_main() {
    main(800, 799, 1);
}
#[test(should_fail)]
fn test_should_fail_receiver_is_different() {
    main(798, 799, 0);
}

#[test(should_fail)]
fn test_should_fail_receiver_same_low_threshold() {
    main(750, 799, 1);
}

#[test(should_fail)]
fn test_should_fail_receiver_same_same_score() {
    main(799, 799, 1);
}

#[test(should_fail)]
fn test_should_fail_threshold_same_receiver_different() {
    main(799, 799, 0);
}