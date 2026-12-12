// Course: CSC378 NET Centric Computing
// Unit 4: Understanding Tag Helpers - writing custom tag helpers
// Two custom tag helpers: <email address="..."> becomes a mailto link, and an
// attribute-targeted helper that adds Bootstrap classes to any <div bs-alert="...">.
// Usage view: programs/razor/nc_custom_tag_helper.cshtml (-> Views/Home/TagHelpers.cshtml).
// Register in Views/_ViewImports.cshtml:  @addTagHelper *, College   (College = project assembly name)
// Setup: dotnet new mvc -o College; add this file; add action  public IActionResult TagHelpers() => View();  to HomeController
// (ASP.NET Core 6+)
using Microsoft.AspNetCore.Razor.TagHelpers;

namespace College.TagHelpers
{
    // <email address="info@tu.edu.np">Contact us</email>
    [HtmlTargetElement("email")]
    public class EmailTagHelper : TagHelper
    {
        public string Address { get; set; } = "";         // bound from the address="..." attribute

        public override async System.Threading.Tasks.Task ProcessAsync(TagHelperContext context, TagHelperOutput output)
        {
            output.TagName = "a";                           // replace <email> with <a>
            output.Attributes.SetAttribute("href", "mailto:" + Address);
            var content = await output.GetChildContentAsync();
            if (content.IsEmptyOrWhiteSpace)
                output.Content.SetContent(Address);         // SetContent HTML-encodes the text
        }
    }

    // <div bs-alert="warning">Fee deadline is near</div>
    [HtmlTargetElement("div", Attributes = "bs-alert")]
    public class AlertTagHelper : TagHelper
    {
        [HtmlAttributeName("bs-alert")]
        public string Kind { get; set; } = "info";

        public bool Dismissible { get; set; }              // dismissible="true"

        public override void Process(TagHelperContext context, TagHelperOutput output)
        {
            string css = "alert alert-" + Kind + (Dismissible ? " alert-dismissible" : "");
            output.Attributes.SetAttribute("class", css);
            output.Attributes.SetAttribute("role", "alert");
            if (Dismissible)
                output.PostContent.SetHtmlContent(
                    "<button type=\"button\" class=\"btn-close\" data-bs-dismiss=\"alert\"></button>");
        }
    }
}
