--Mystic Fauna Hippogrif
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 m.xyz(c,m.mon)
 local f=function(e,c) return (c:HasLevel() and c:IsLevelBelow(2)) or (c:IsType(TYPE_XYZ) and c:IsRankBelow(2)) end
 for _,code in ipairs({EFFECT_CANNOT_DISABLE_SUMMON,EFFECT_CANNOT_DISABLE_SPSUMMON}) do m.field(c,code,LOCATION_MZONE,LOCATION_MZONE,LOCATION_MZONE,f,1) end
 m.reg(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_QUICK_O,EVENT_SPSUMMON,LOCATION_MZONE,0,CATEGORY_DISABLE_SUMMON|CATEGORY_DESTROY,nil,{2,id},function(e,tp,eg,ep)
 return ep==1-tp and Duel.GetCurrentChain()==0 and eg:IsExists(function(c) return c:IsLevelAbove(3) or c:IsRankAbove(3) end,1,nil)
 end,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end;Duel.SetOperationInfo(0,CATEGORY_DISABLE_SUMMON,eg,#eg,0,0);Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,#eg,0,0) end,function(e,tp,eg) Duel.NegateSummon(eg);Duel.Destroy(eg,REASON_EFFECT) end)
 m.reg(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,nil,nil,nil,nil,m.detach,nil,m.hippogrif)
end
s.listed_series={0x40a}
