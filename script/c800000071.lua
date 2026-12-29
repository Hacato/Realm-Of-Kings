--Graydeux the Eternal Grayscale Entity
Duel.LoadScript("grayscale-utility.lua")
local s,id=GetID()
local p=Grayscale
function s.initial_effect(c)
 c:EnableReviveLimit()
 Xyz.AddProcedure(c,p.lightfiend,12,2,nil,nil,Xyz.InfiniteMats)
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_FIELD);e0:SetCode(EFFECT_SPSUMMON_PROC)
 e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE);e0:SetRange(LOCATION_EXTRA)
 e0:SetDescription(aux.Stringid(id,3));e0:SetValue(SUMMON_TYPE_XYZ)
 e0:SetCondition(s.altcon);e0:SetTarget(s.alttg);e0:SetOperation(s.altop);c:RegisterEffect(e0)
 p.effect(c,0,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,{id,0},CATEGORY_LEAVE_GRAVE,EFFECT_FLAG_DELAY,s.ovcon,nil,s.ovtg,s.ovop)
 p.effect(c,1,EFFECT_TYPE_QUICK_O,EVENT_CHAINING,LOCATION_MZONE,{id,1},nil,nil,function(e,tp,eg,ep,ev,re,r,rp) return rp==1-tp end,p.detach(2),nil,s.chop)
 local e1=p.effect(c,nil,EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS,EVENT_ADJUST,LOCATION_MZONE,nil,nil,EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE,nil,nil,nil,s.winop)
 local e2=e1:Clone();e2:SetCode(EVENT_SPSUMMON_SUCCESS);c:RegisterEffect(e2)
end
s.listed_series={0x2410}
function s.altcon(e,c)
 if c==nil then return true end
 return p.alt_can(c,c:GetControler())
end
function s.alttg(e,tp,eg,ep,ev,re,r,rp,c)
 local sg=p.alt_select(e:GetHandler(),tp)
 if #sg~=2 then return false end
 sg:KeepAlive();e:SetLabelObject(sg);return true
end
function s.altop(e,tp,eg,ep,ev,re,r,rp,c)
 local c=e:GetHandler();local sg=e:GetLabelObject()
 c:SetMaterial(sg);Duel.Overlay(c,sg,false);sg:DeleteGroup()
end
function s.ovcon(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ) end
function s.ovtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(p.attmat,tp,0,LOCATION_MZONE,1,nil,e,tp,e:GetHandler()) end
end
function s.ovop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local count=Duel.GetMatchingGroupCount(p.face,tp,LOCATION_MZONE,0,nil)
 if count<=0 then return end
 local g=Duel.GetMatchingGroup(p.attmat,tp,0,LOCATION_MZONE,nil,e,tp,c)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL);local sg=g:Select(tp,1,math.min(count,#g),nil)
 if #sg>0 then Duel.Overlay(c,sg) end
end
function s.chop(e,tp,eg,ep,ev,re,r,rp)
 Duel.ChangeTargetCard(ev,Group.CreateGroup());Duel.ChangeChainOperation(ev,s.rewrite)
end
function s.xfilter(c,e,p1)
 return p.xyz(c) and Duel.IsExistingMatchingCard(p.attmat,p1,LOCATION_MZONE,LOCATION_MZONE,1,c,e,p1,c)
end
function s.rewrite(e,tp)
 local p1=1-tp
 local g=Duel.GetMatchingGroup(s.xfilter,p1,LOCATION_MZONE,0,nil,e,p1)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,p1,HINTMSG_XMATERIAL);local xc=g:Select(p1,1,1,nil):GetFirst()
 Duel.Hint(HINT_SELECTMSG,p1,HINTMSG_XMATERIAL);local tc=Duel.SelectMatchingCard(p1,p.attmat,p1,LOCATION_MZONE,LOCATION_MZONE,1,1,xc,e,p1,xc):GetFirst()
 if tc then Duel.Overlay(xc,tc) end
end
function s.winop(e,tp)
 local c=e:GetHandler()
 if c:IsFaceup() and c:GetOverlayCount()>=10 then Duel.Win(c:GetControler(),0x61) end
end
