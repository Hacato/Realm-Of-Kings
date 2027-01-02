--Forest of the Mystic Fauna
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 m.reg(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN)
 m.field(c,EFFECT_INDESTRUCTABLE_EFFECT,LOCATION_FZONE,LOCATION_ONFIELD,LOCATION_ONFIELD,function(e,c) return c~=e:GetHandler() and c:IsFaceup() and c:IsSetCard(m.SET) end,1)
 m.field(c,EFFECT_AVOID_BATTLE_DAMAGE,LOCATION_FZONE,LOCATION_MZONE,0,aux.TargetBoolFunction(m.face),1)
 local e=m.reg(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS,EFFECT_DESTROY_REPLACE,LOCATION_FZONE,2,nil,EFFECT_FLAG_SINGLE_RANGE,nil,nil,nil,s.reptg,s.repop)
 m.reg(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,LOCATION_FZONE,0,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY,nil,function(e,tp,eg) return eg:IsExists(function(c) return c:IsType(TYPE_XYZ) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp) end,1,nil) end,nil,m.sptg(LOCATION_GRAVE,function(c) return c:IsType(TYPE_SYNCHRO) and c:IsLevelBelow(4) end),m.spop(LOCATION_GRAVE,function(c) return c:IsType(TYPE_SYNCHRO) and c:IsLevelBelow(4) end))
 m.reg(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,LOCATION_FZONE,1,CATEGORY_TOHAND|CATEGORY_SEARCH,EFFECT_FLAG_DELAY,1,function(e,tp,eg) return eg:IsExists(Card.IsSummonType,1,nil,SUMMON_TYPE_XYZ) end,nil,s.thtg,s.thop)
end
s.listed_series={0x40a};s.listed_names={31677606}
function s.repfilter(c) return c:IsSetCard(m.SET) and c:IsAbleToDeck() and (not c:IsLocation(LOCATION_ONFIELD) or c:IsFaceup()) end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return not c:IsReason(REASON_REPLACE) and (c:IsReason(REASON_EFFECT) or c:IsReason(REASON_BATTLE)) and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.repfilter),tp,LOCATION_HAND|LOCATION_ONFIELD|LOCATION_GRAVE,0,1,c) end
 if not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return false end
 return true
end
function s.repop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.repfilter),tp,LOCATION_HAND|LOCATION_ONFIELD|LOCATION_GRAVE,0,1,1,e:GetHandler())
 if #g>0 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
end
function s.thf(c) return c:IsCode(31677606) and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local xc=eg:Filter(Card.IsSummonType,nil,SUMMON_TYPE_XYZ):GetFirst();local p=xc and xc:GetControler() or tp
 if chk==0 then return Duel.IsExistingMatchingCard(s.thf,p,LOCATION_DECK,0,1,nil) end
 e:SetLabel(p);Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,p,LOCATION_DECK)
end
function s.thop(e,tp)
 local p=e:GetLabel()
 if p~=tp and not Duel.SelectYesNo(p,aux.Stringid(id,1)) then return end
 Duel.Hint(HINT_SELECTMSG,p,HINTMSG_ATOHAND);local g=Duel.SelectMatchingCard(p,s.thf,p,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,tp,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
end
