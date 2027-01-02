local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.xyzbase(c,7,2);W.place(c)
 local tg,op=W.summon(LOCATION_EXTRA);W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_PZONE,nil,true,tg,op,nil,nil,CATEGORY_SPECIAL_SUMMON)
 W.pop(c,"ban",true,LOCATION_SZONE|LOCATION_FZONE,"both",nil,function() return c:GetOverlayCount()>=2 end,Cost.DetachFromSelf(1),true)
 W.single(c,EFFECT_UPDATE_ATTACK,function()return c:GetOverlayCount()*100 end,function() return c:GetOverlayCount()>=3 end)
 W.single(c,EFFECT_UPDATE_DEFENSE,function()return c:GetOverlayCount()*100 end,function() return c:GetOverlayCount()>=3 end)
 local function con(e,tp,eg) return c:GetOverlayCount()>=4 and eg:IsExists(Card.IsSummonPlayer,1,nil,1-tp) end
 local e=W.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_SUMMON_SUCCESS,LOCATION_MZONE,nil,id,nil,function(e,tp,eg) Duel.Destroy(eg:Filter(function(tc) return tc:IsSummonPlayer(1-tp) and tc:IsLocation(LOCATION_MZONE) end,nil),REASON_EFFECT) end,con,Cost.DetachFromSelf(2),CATEGORY_DESTROY,EFFECT_FLAG_DELAY)
 for _,code in ipairs({EVENT_SPSUMMON_SUCCESS,EVENT_FLIP_SUMMON_SUCCESS}) do local es=e:Clone();es:SetCode(code);c:RegisterEffect(es) end
end
