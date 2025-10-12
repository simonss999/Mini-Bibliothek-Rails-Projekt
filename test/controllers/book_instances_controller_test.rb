require "test_helper"

class BookInstancesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @book_instance = book_instances(:one)
  end

  test "should get index" do
    get book_instances_url
    assert_response :success
  end

  test "should get new" do
    get new_book_instance_url
    assert_response :success
  end

  test "should create book_instance" do
    assert_difference("BookInstance.count") do
      post book_instances_url, params: { book_instance: { book_id: @book_instance.book_id, due_back: @book_instance.due_back, status: @book_instance.status, user_id: @book_instance.user_id } }
    end

    assert_redirected_to book_instance_url(BookInstance.last)
  end

  test "should show book_instance" do
    get book_instance_url(@book_instance)
    assert_response :success
  end

  test "should get edit" do
    get edit_book_instance_url(@book_instance)
    assert_response :success
  end

  test "should update book_instance" do
    patch book_instance_url(@book_instance), params: { book_instance: { book_id: @book_instance.book_id, due_back: @book_instance.due_back, status: @book_instance.status, user_id: @book_instance.user_id } }
    assert_redirected_to book_instance_url(@book_instance)
  end

  test "should destroy book_instance" do
    assert_difference("BookInstance.count", -1) do
      delete book_instance_url(@book_instance)
    end

    assert_redirected_to book_instances_url
  end
end
