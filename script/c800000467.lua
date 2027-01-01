--Fantastic Stage of Dusk and Dawn
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
 e:SetCode(EFFECT_ADD_CODE)
 -- OCGCore supports printed name plus one additional normal code.
 -- Tower is implemented natively. Future Fallen City consumers must also test
 -- this card's original ID (800000467); 800000471 is reserved only.
 e:SetValue(800000375)
 c:RegisterEffect(e)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_ACTIVATE)
 e3:SetCode(EVENT_FREE_CHAIN)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,0))
 e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e4:SetRange(LOCATION_FZONE)
 e4:SetCode(EVENT_DESTROYED)
 e4:SetProperty(EFFECT_FLAG_DELAY)
 e4:SetTarget(s.tg)
 e4:SetOperation(s.op)
 c:RegisterEffect(e4)
end
s.listed_names={800000375,800000471}
s.listed_series={0x9008,0x1a02}
function s.filter(c,e,tp,lv,atk,def)
 return c:IsSetCard(0x1a02) and c:HasLevel() and c:IsLevel(lv) and c:GetAttack()==atk and c:GetDefense()==def and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.match(c,e,tp)
 local lv,atk,def=c:GetPreviousLevelOnField(),c:GetPreviousAttackOnField(),c:GetPreviousDefenseOnField()
 return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousSetCard(0x9008) and lv>0 and atk>=0 and def>=0 and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_HAND|LOCATION_DECK,0,1,nil,e,tp,lv,atk,def)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and eg:IsExists(s.match,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 local tc=eg:Filter(s.match,nil,e,tp):Select(tp,1,1,nil):GetFirst()
 e:SetLabel(tc:GetPreviousLevelOnField(),tc:GetPreviousAttackOnField(),tc:GetPreviousDefenseOnField())
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK)
end
function s.op(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local lv,atk,def=e:GetLabel()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_HAND|LOCATION_DECK,0,1,1,nil,e,tp,lv,atk,def)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
