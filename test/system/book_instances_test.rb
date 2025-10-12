require "application_system_test_case"

class BookInstancesTest < ApplicationSystemTestCase
  setup do
    @book_instance = book_instances(:one)
  end

  test "visiting the index" do
    visit book_instances_url
    assert_selector "h1", text: "Book instances"
  end

  test "should create book instance" do
    visit book_instances_url
    click_on "New book instance"

    fill_in "Book", with: @book_instance.book_id
    fill_in "Due back", with: @book_instance.due_back
    fill_in "Status", with: @book_instance.status
    fill_in "User", with: @book_instance.user_id
    click_on "Create Book instance"

    assert_text "Book instance was successfully created"
    click_on "Back"
  end

  test "should update Book instance" do
    visit book_instance_url(@book_instance)
    click_on "Edit this book instance", match: :first

    fill_in "Book", with: @book_instance.book_id
    fill_in "Due back", with: @book_instance.due_back
    fill_in "Status", with: @book_instance.status
    fill_in "User", with: @book_instance.user_id
    click_on "Update Book instance"

    assert_text "Book instance was successfully updated"
    click_on "Back"
  end

  test "should destroy Book instance" do
    visit book_instance_url(@book_instance)
    click_on "Destroy this book instance", match: :first

    assert_text "Book instance was successfully destroyed"
  end
end
